import 'package:flutter/material.dart';
import 'login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Event Booking App',
      theme: ThemeData(
        useMaterial3: true,
        // Define our custom colors
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A237E), // Deep Navy Blue
          primary: const Color(0xFF1A237E),   // Navy (Buttons, AppBars)
          secondary: const Color(0xFFD4AF37), // Gold (Accents, Floating Buttons)
          surface: const Color(0xFFF5F5F5),   // Light Grey (Backgrounds)
        ),

        // This makes all AppBars (Top Bars) White with Black text automatically
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black, // Text color
          elevation: 0,
        ),

        // This makes all ElevatedButtons (The filled ones) Navy Blue
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1A237E), // Navy
            foregroundColor: Colors.white,            // White Text
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10), // Rounded corners
            ),
          ),
        ),
      ),
      home: const LoginScreen(),
    ); // <--- You were missing this closing parenthesis and semicolon
  }
}