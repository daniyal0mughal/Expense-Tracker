import 'package:expense_tracker/screens/Dashboard/dashboadrd.dart';
import 'package:expense_tracker/screens/auth/signin.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/core/theme.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _openNextScreen();
  }

  Future<void> _openNextScreen() async {
    await Future<void>.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    final destination = FirebaseAuth.instance.currentUser == null
        ? const SignInScreen()
        : const DashboardScreen();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => destination),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppTheme.primaryColor,

      body: Center(
        child: Text(
          'Expense Tracker',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
