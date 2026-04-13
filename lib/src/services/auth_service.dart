import 'dart:async';
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService {
  final _storage = const FlutterSecureStorage();
  final String _authUrl = 'https://api.intra.42.fr/oauth/authorize';
  final String _tokenUrl = 'https://api.intra.42.fr/oauth/token';

  // monitor token expiry and auto-logout when expired
  Timer? _expirationTimer;
  Function()? _onTokenExpired;
  static const int _checkIntervalSeconds = 10; // Check every 10 seconds

  // open browser for oauth 2.0 authentication with 42 intra
  Future<void> login() async {
    final clientId = dotenv.env['CLIENT_ID']!;
    final redirectUri = dotenv.env['REDIRECT_URI']!;

    print("DEBUG: Starting login with CLIENT_ID: $clientId");
    print("DEBUG: Redirect URI: $redirectUri");

    // 1. open browser to authenticate
    final url = Uri.parse(
      '$_authUrl?client_id=$clientId&redirect_uri=$redirectUri&response_type=code',
    );

    try {
      print("DEBUG: Opening auth URL: ${url.toString()}");
      final result = await FlutterWebAuth2.authenticate(
        url: url.toString(),
        callbackUrlScheme: "my42app", // must match redirect_uri scheme
      );

      print("DEBUG: Auth callback received: $result");

      // 2. extract authorization code from callback
      final code = Uri.parse(result).queryParameters['code'];
      if (code != null) {
        print("DEBUG: Authorization code extracted: $code");
        await _exchangeCodeForToken(code);
      } else {
        throw Exception("Authorization code not found in callback.");
      }
    } catch (e) {
      print("ERROR: Login failed: $e");
      throw Exception("Login failed: $e");
    }
  }

  // exchange oauth authorization code for jwt access token
  Future<void> _exchangeCodeForToken(String code) async {
    try {
      print("DEBUG: Exchanging code for token");
      print("DEBUG: Client ID: ${dotenv.env['CLIENT_ID']}");
      print("DEBUG: Redirect URI: ${dotenv.env['REDIRECT_URI']}");
      print("DEBUG: Code: $code");

      // use http basic auth with base64 encoded clientid:clientsecret
      final clientId = dotenv.env['CLIENT_ID']!;
      final clientSecret = dotenv.env['CLIENT_SECRET']!;
      final credentials = base64Encode(utf8.encode('$clientId:$clientSecret'));

      final response = await http.post(
        Uri.parse(_tokenUrl),
        headers: {
          'Authorization': 'Basic $credentials',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'grant_type': 'authorization_code',
          'code': code,
          'redirect_uri': dotenv.env['REDIRECT_URI']!,
        },
      );

      print("DEBUG: Token Response Status: ${response.statusCode}");
      print("DEBUG: Token Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final tokenData = json.decode(response.body);
        print("DEBUG: Token received successfully");
        print(
          "DEBUG: Access Token: ${tokenData['access_token']?.substring(0, 20)}...",
        );
        await _saveTokens(tokenData);
      } else if (response.statusCode == 401) {
        print("ERROR: 401 Unauthorized - Credentials rejected");
        print("ERROR: Response: ${response.body}");
        throw Exception(
          "401 Unauthorized: Invalid credentials. Verify CLIENT_ID and CLIENT_SECRET match your 42 OAuth app settings.",
        );
      } else {
        print("ERROR: Failed with status ${response.statusCode}");
        print("ERROR: Response: ${response.body}");
        throw Exception(
          "Failed to get token: ${response.statusCode} - ${response.body}",
        );
      }
    } catch (e) {
      print("ERROR: Token exchange failed: $e");
      rethrow;
    }
  }

  // get expires_at datetime from storage, returns null if missing
  Future<DateTime?> _getExpiresAtTime() async {
    final expiresAtStr = await _storage.read(key: 'expires_at');
    if (expiresAtStr == null) return null;
    return DateTime.parse(expiresAtStr);
  }

  // check if jwt token is still valid, returns null if expired or missing (forces re-login)
  Future<String?> getValidAccessToken() async {
    final accessToken = await _storage.read(key: 'access_token');
    final expiresAt = await _getExpiresAtTime();

    if (accessToken == null || expiresAt == null) return null;

    // token has expired - force re-login
    if (DateTime.now().isAfter(expiresAt)) {
      await logout();
      return null;
    }

    return accessToken;
  }

  // check if token is expired (useful for ui status checks)
  Future<bool> isTokenExpired() async {
    final expiresAt = await _getExpiresAtTime();
    if (expiresAt == null) return true;
    return DateTime.now().isAfter(expiresAt);
  }

  // get remaining time until token expires
  Future<Duration?> getRemainingTokenTime() async {
    final expiresAt = await _getExpiresAtTime();
    if (expiresAt == null) return null;

    final remaining = expiresAt.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  // save access token, refresh token, and expiration time to secure storage
  Future<void> _saveTokens(Map<String, dynamic> data) async {
    // jwt expires based on token_expiration_minutes from .env
    final tokenExpirationMinutes = int.parse(
      dotenv.env['TOKEN_EXPIRATION_MINUTES'] ?? '10',
    );
    final expiresAt = DateTime.now().add(
      Duration(minutes: tokenExpirationMinutes),
    );

    // write all values to storage
    await _storage.write(key: 'access_token', value: data['access_token']);
    await _storage.write(key: 'refresh_token', value: data['refresh_token']);
    await _storage.write(key: 'expires_at', value: expiresAt.toIso8601String());

    // give the os a breather - 500ms delay helps keychain/keystore settle
    await Future.delayed(const Duration(milliseconds: 500));

    print("JWT token saved with 5-minute expiration.");
    print("Token expires at: $expiresAt");

    // start monitoring token expiration
    startTokenExpirationMonitor();
  }

  // start monitoring token expiration - checks periodically and auto-logs out when expired
  void startTokenExpirationMonitor({Function()? onTokenExpired}) {
    // stop any existing timer
    _expirationTimer?.cancel();

    // store the callback
    _onTokenExpired = onTokenExpired;

    print(
      "DEBUG: Starting token expiration monitor (checks every $_checkIntervalSeconds seconds)",
    );

    // check token expiration every n seconds
    _expirationTimer = Timer.periodic(
      Duration(seconds: _checkIntervalSeconds),
      (_) async {
        final isExpired = await isTokenExpired();
        if (isExpired) {
          print("WARNING: Token has expired! Auto-logging out...");
          _expirationTimer?.cancel();
          await logout();
          _onTokenExpired?.call(); // notify listener (e.g., navigate to login)
        }
      },
    );
  }

  // stop monitoring token expiration and cancel the timer
  void stopTokenExpirationMonitor() {
    _expirationTimer?.cancel();
    _expirationTimer = null;
    print("DEBUG: Token expiration monitor stopped");
  }

  // clear all tokens from secure storage and stop monitoring
  Future<void> logout() async {
    stopTokenExpirationMonitor();
    await _storage.deleteAll();
  }
}
