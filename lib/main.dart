// lib/main.dart
import 'package:flutter/material.dart';
import 'splash_screen.dart';
import 'auth/login_screen.dart';
import 'auth/registration_screen.dart';

void main() {
  runApp(const EVFleetApp());
}

class EVFleetApp extends StatelessWidget {
  const EVFleetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EV Fleet Management',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegistrationScreen(),
        // Note: operator-selection and otp routes require parameters, so they are navigated to programmatically
        // Add your existing dashboard routes
      },
    );
  }
}