import 'dart:io'; // Need this for FileImage
import 'package:flutter/material.dart';
import 'customize_booking_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';

class DetailsScreen extends StatelessWidget {
  final String title;
  final String price;
  final String description; // <--- NEW VARIABLE
  final String imagePath;

  const DetailsScreen({
    super.key,
    required this.title,
    required this.price,
    required this.description, // <--- REQUIRED NOW
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    // Check if image is local file or asset
    bool isLocalFile = imagePath.contains('/');
    ImageProvider imageProvider;
    if (isLocalFile) {
      imageProvider = FileImage(File(imagePath));
    } else {
      imageProvider = AssetImage(imagePath);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. BACK BUTTON
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                  label: const Text("Back", style: TextStyle(color: Colors.black)),
                ),
              ),
            ),

            // 2. LARGE HERO IMAGE (Dynamic)
            SizedBox(
              height: 250,
              width: double.infinity,
              child: Image(
                image: imageProvider,
                fit: BoxFit.cover,
                errorBuilder: (c, o, s) => const Icon(Icons.broken_image, size: 100),
              ),
            ),

            // 3. DETAILS CONTENT
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Price: $price per guest",
                        style: const TextStyle(
                            fontSize: 20,
                            color: Color(0xFFA48425),
                            fontWeight: FontWeight.w600
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "Description:",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),

                      // HERE IS THE FIX: Use the real description!
                      Text(
                        description,
                        style: const TextStyle(color: Colors.black, fontSize: 16),
                      ),

                      const SizedBox(height: 20),
                      const Text(
                        "Includes:",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      // Hardcoded includes are fine for now as discussed
                      const Text(
                          "• Full Service Staff\n• Cutlery & Crockery\n• Beverage Station",
                          style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),

            // 4. BOOK BUTTON
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();

                    if (!context.mounted) return;

                    final int? userId = prefs.getInt('userId');

                    if (userId == null) {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text("Login Required"),
                          content: const Text("You need to register or log in to book a package."),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Cancel"),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                                      (route) => false,
                                );
                              },
                              child: const Text("Log In"),
                            ),
                          ],
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CustomizeBookingScreen(
                            packageTitle: title,
                            // Parse price safely
                            basePrice: double.tryParse(price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0,
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text("BOOK THIS PACKAGE", style: TextStyle(fontSize: 16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}