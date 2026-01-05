import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_helper.dart';
import 'details_screen.dart';
import 'login_screen.dart';
import 'my_bookings_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  // 1. VARIABLE TO HOLD REAL DATA
  List<Map<String, dynamic>> _menuPackages = [];
  bool _isLoading = true;
  String _userName = "User";

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // 2. FETCH DATA FROM DATABASE
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('userName') ?? "User";

    // GET PACKAGES FROM SQLITE
    final data = await DatabaseHelper().getMenuPackages();

    if (mounted) {
      setState(() {
        _userName = name;
        _menuPackages = data; // <--- Update the list with real data
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A237E),
        elevation: 0,
        automaticallyImplyLeading: false, // Hide back button
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Welcome Back,", style: TextStyle(fontSize: 14, color: Colors.white70)),
            Text(_userName, style: const TextStyle(fontSize: 18, color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const MyBookingsScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if (!mounted) return;
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16.0),
              color: const Color(0xFF1A237E),
              width: double.infinity,
              child: const Text(
                "Select a Package",
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),

            // 3. DYNAMIC LIST VIEW
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _menuPackages.isEmpty
                  ? const Center(child: Text("No packages available yet."))
                  : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _menuPackages.length,
                itemBuilder: (context, index) {
                  final item = _menuPackages[index];

                  // Image Logic (Gallery vs Asset)
                  bool isLocalFile = item['imagePath'] != null && item['imagePath'].toString().contains('/');
                  ImageProvider imageProvider;

                  if (item['imagePath'] != null) {
                    if (isLocalFile) {
                      imageProvider = FileImage(File(item['imagePath']));
                    } else {
                      imageProvider = AssetImage(item['imagePath']);
                    }
                  } else {
                    imageProvider = const AssetImage('assets/images/logo.png'); // Fallback
                  }

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailsScreen(
                            title: item['title'],
                            price: item['price'],
                            // NEW: Pass the real description from database!
                            description: item['description'] ?? "No description provided.",
                            imagePath: item['imagePath'] ?? 'assets/images/logo.png',
                          ),
                        ),
                      );
                    },
                    child: Card(
                      // ... (rest of your card code stays the same)
                      margin: const EdgeInsets.only(bottom: 20),
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // IMAGE
                          Container(
                            height: 180,
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                              image: DecorationImage(
                                image: imageProvider,
                                fit: BoxFit.cover,
                                onError: (e, s) => const Icon(Icons.broken_image, size: 50),
                              ),
                            ),
                          ),
                          // TEXT CONTENT
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  item['title'],
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  item['price'],
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}