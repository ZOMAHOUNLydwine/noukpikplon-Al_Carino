import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({Key? key}) : super(key: key);

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // Wait a bit for the splash feel
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (AuthService.token == null) {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
      return;
    }

    try {
      final user = await AuthService.getUserProfile();
      
      if (mounted) {
        // If user has no learning language set, send to onboarding intro
        if (user['learning_language_id'] == null) {
          Navigator.pushReplacementNamed(context, '/onboarding');
        } 
        // If user has no level set, they might need the placement test
        else if (user['current_level_id'] == null) {
          Navigator.pushReplacementNamed(context, '/onboarding_flags');
        }
        // Otherwise, they are ready for the home screen
        else {
          Navigator.pushReplacementNamed(context, '/home');
        }
      }
    } catch (e) {
      // If error fetching profile, maybe token is expired
      if (mounted) {
        AuthService.logout();
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
