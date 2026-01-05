import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_helper.dart';
import 'register_screen.dart';
import 'menu_screen.dart';
import 'admin_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // We use a key to show the "loading" or error messages
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey, // Add key to Scaffold
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. LOGO
              SizedBox(
                height: 200,
                child: Center(
                  child: Image.asset(
                    'assets/images/logo.png', // Ensure this file exists!
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // 2. EMAIL INPUT
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // 3. PASSWORD INPUT
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Password",
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // 4. FORGOT PASSWORD (Visual only for now)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: const Text("Forgot Password?", style: TextStyle(color: Colors.grey)),
                ),
              ),
              const SizedBox(height: 20),

              // 5. LOGIN BUTTON (With Database Logic)
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    // A. Get inputs
                    String email = _emailController.text.trim();
                    String password = _passwordController.text.trim();

                    if (email.isEmpty || password.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Please fill in all fields")),
                      );
                      return;
                    }

                    // B. Check Database
                    var user = await DatabaseHelper().loginUser(email, password);

                    if (user != null) {
                      // LOGIN SUCCESS!
                      print("User Found: ${user['name']}");

                      // C. Save Session (Keep user logged in)
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setInt('userId', user['id']);
                      await prefs.setString('userRole', user['role']);
                      await prefs.setString('userName', user['name']);

                      // D. Redirect based on Role
                      if (!mounted) return; // Safety check

                      if (user['role'] == 'admin') {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
                        );
                      } else {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const MenuScreen()),
                        );
                      }
                    } else {
                      // LOGIN FAILED
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Invalid Email or Password"),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  // Note: Colors are handled by main.dart Theme now!
                  style: ElevatedButton.styleFrom(),
                  child: const Text("Log in", style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 20),

              // 6. REGISTER BUTTON
              SizedBox(
                height: 50,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RegisterScreen()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF1A237E)), // Navy Border
                  ),
                  child: const Text(
                    "Register",
                    style: TextStyle(fontSize: 18, color: Color(0xFF1A237E)),

                  ),
                ),
              ),
              // ... Register Button is above here

              const SizedBox(height: 10),

              // 7. CONTINUE AS GUEST BUTTON
              TextButton(
                onPressed: () async {
                  // A. Clear any old login data just to be safe
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.remove('userId');
                  await prefs.remove('userRole');

                  // B. Go to Menu (As a Guest)
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const MenuScreen()),
                  );
                },
                child: const Text(
                  "Continue as Guest",
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );

  }
}