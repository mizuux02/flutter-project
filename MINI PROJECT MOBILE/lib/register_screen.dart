import 'package:flutter/material.dart';
import 'database_helper.dart';
// import 'login_screen.dart'; // Not strictly needed if we just use pop()

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // 1. ADD THE FORM KEY (This fixes the first error)
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _fullnameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  // 2. UPDATED HELPER: Uses TextFormField instead of TextField
  // (This is required for the .validate() check to work)
  Widget _buildTextField(String hint, TextEditingController controller, {bool isPassword = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '$hint cannot be empty';
          }
          return null;
        },
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey[300],
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          // 3. WRAP CONTENT IN A FORM WIDGET
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // HEADER
                const Text(
                  "Create new\nAccount",
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 30),

                // FORM FIELDS
                _buildTextField("FULLNAME", _fullnameController),
                _buildTextField("USERNAME", _usernameController),
                _buildTextField("PHONE NUMBER", _phoneController),
                _buildTextField("EMAIL", _emailController),
                _buildTextField("PASSWORD", _passwordController, isPassword: true),
                _buildTextField("CONFIRM PASSWORD", _confirmPasswordController, isPassword: true),

                const SizedBox(height: 20),

                // SIGN UP BUTTON
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      // Validate the form (Check if fields are empty)
                      if (_formKey.currentState!.validate()) {

                        // Check if passwords match
                        if (_passwordController.text != _confirmPasswordController.text) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Passwords do not match!")),
                          );
                          return;
                        }

                        // Prepare data
                        Map<String, dynamic> newUser = {
                          'email': _emailController.text,
                          'password': _passwordController.text,
                          // 4. FIX: Use _fullnameController here (Fixes the second error)
                          'name': _fullnameController.text,
                          'phone': _phoneController.text,
                          'role': 'user',
                        };

                        // Save to SQLite
                        try {
                          await DatabaseHelper().registerUser(newUser);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Registration Successful! Please Login.")),
                          );

                          Navigator.pop(context); // Go back to Login

                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Email already exists or Error saving!")),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("Sign up", style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(height: 15),

                // ALREADY REGISTERED LINK
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Already Registered? Log in here.",
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}