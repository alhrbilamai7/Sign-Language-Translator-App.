// t2 Core Packages Imports
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_language_2/features/skeleton/skeleton.dart';

import '../core/Services/Auth/auth.service.dart';
import '../core/Services/Auth/src/Providers/auth_provider.dart';
import 'authentication/presentation/pages/landing.screen.dart';

// t3 Models
// t1 Exports
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 1)).then((_) => _navigate());
  }

  //SECTION - Action Callbacks
  Future<void> _navigate() async {
    final isLoggedIn = await AuthService(
      authProvider: FirebaseAuthProvider(
        firebaseAuth: FirebaseAuth.instance,
      ),
    ).isUserLoggedIn().first;

    if (!mounted) return;

    if (isLoggedIn != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Skeleton()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LandingScreen()),
      );
    }
  }

  //!SECTION

  @override
  Widget build(BuildContext context) {
    //SECTION - Build Return
    return Scaffold(
      body: Image.asset(
        "assets/images/splash_screen.png",
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
    //!SECTION
  }
}
