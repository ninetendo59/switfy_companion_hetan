import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  // handle login button tap - authenticate user and navigate to dashboard
  Future<void> _handleLogin() async {
    setState(() => _isLoading = true);
    try {
      await _authService.login();

      // retry logic - check for token up to 3 times with delays
      String? token;
      for (int i = 0; i < 3; i++) {
        token = await _authService.getValidAccessToken();
        if (token != null) break;
        await Future.delayed(const Duration(milliseconds: 500));
      }

      if (token != null && mounted) {
        // success - move to dashboard
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
      } else {
        throw Exception(
          "Storage Delay: Token not found after login. Please try again.",
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // build login screen with loading state and login button
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : ElevatedButton.icon(
                onPressed: _handleLogin,
                icon: const Icon(Icons.login),
                label: const Text('Login with 42'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 15,
                  ),
                ),
              ),
      ),
    );
  }
}
