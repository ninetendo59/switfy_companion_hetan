import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  // check if user is already logged in with valid token, navigate accordingly
  Future<void> _checkLoginStatus() async {
    // 1. play dummy animation for at least 2 seconds
    await Future.delayed(const Duration(seconds: 2));

    // 2. check if token already expired while app was off
    final isExpired = await _authService.isTokenExpired();
    if (isExpired) {
      print("DEBUG: Token was already expired - auto-logging out");
      await _authService.logout();
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
      return;
    }

    // 3. check if we have a valid token
    final token = await _authService.getValidAccessToken();

    if (!mounted) return;

    // 4. navigate accordingly
    if (token != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } else {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  // build splash screen with logo and loading indicator
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        // replace this with a lottie or rive animation later
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FlutterLogo(size: 100),
            SizedBox(height: 20),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
