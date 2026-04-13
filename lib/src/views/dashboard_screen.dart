import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'skills_modal.dart';
import 'projects_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthService _authService = AuthService();
  Map<String, dynamic>? userData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchUserData();

    // start token expiration monitor - auto logout when expired
    _authService.startTokenExpirationMonitor(
      onTokenExpired: () {
        print("DEBUG: Token expired callback - navigating to login");
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        }
      },
    );
  }

  @override
  void dispose() {
    // stop monitoring when leaving dashboard
    _authService.stopTokenExpirationMonitor();
    super.dispose();
  }

  // fetch user data from 42 intra api using valid token
  Future<void> _fetchUserData() async {
    try {
      final token = await _authService.getValidAccessToken();
      if (token == null)
        throw Exception("Session expired. Please log in again.");

      final response = await http.get(
        Uri.parse('https://api.intra.42.fr/v2/me'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        setState(() {
          userData = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        throw Exception("Failed to load data (Error ${response.statusCode})");
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // clear tokens and navigate back to login screen
  void _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  // build dashboard ui with user profile, skills, and projects sections
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
              ElevatedButton(
                onPressed: _logout,
                child: const Text('Return to Login'),
              ),
            ],
          ),
        ),
      );
    }

    // Safely extract data, respecting API privacy configurations
    final profilePic = userData?['image']?['link'] ?? '';
    final login = userData?['login'] ?? 'Unknown';
    final name = userData?['displayname'] ?? 'Unknown';
    final email = userData?['email'] ?? 'Hidden';
    final wallet = userData?['wallet']?.toString() ?? '0';
    final evaluationPoints = userData?['correction_point']?.toString() ?? '0';
    final location = userData?['location'] ?? 'Unavailable';

    // Extract Cursus Data (Level)
    final cursusUsers = userData?['cursus_users'] as List? ?? [];
    final activeCursus = cursusUsers.isNotEmpty ? cursusUsers.last : {};
    final level = activeCursus['level']?.toString() ?? '0';
    final skills = activeCursus['skills'] as List? ?? [];
    final projects = userData?['projects_users'] as List? ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text('$login\'s Dashboard'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      // Flexible layout for different screen sizes
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Profile & Basic Details
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: profilePic.isNotEmpty
                          ? NetworkImage(profilePic)
                          : null,
                      child: profilePic.isEmpty
                          ? const Icon(Icons.person, size: 50)
                          : null,
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "ID: $login | Level: $level",
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          // Specific details mapping
                          _infoRow(Icons.email, email),
                          _infoRow(Icons.location_on, location),
                          _infoRow(
                            Icons.account_balance_wallet,
                            "$wallet ₳ | $evaluationPoints Eval pts",
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 40),

                // 2. Skills Button
                const Text(
                  "Skills",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.bar_chart),
                    label: Text('View Skills (${skills.length})'),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => SkillsModal(skills: skills),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: Colors.blue.shade600,
                    ),
                  ),
                ),
                const Divider(height: 40),

                // 3. Projects Button
                const Text(
                  "Projects",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.folder_open),
                    label: Text('View Projects (${projects.length})'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ProjectsScreen(projects: projects),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: Colors.teal.shade600,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // build a single info row with icon, text, and ellipsis for overflow
  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(child: Text(text, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
