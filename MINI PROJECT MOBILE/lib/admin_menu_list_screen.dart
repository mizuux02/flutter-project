import 'dart:io'; // <--- NEW: Needed to display photos from gallery
import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'add_menu_package_screen.dart';
import 'edit_menu_package_screen.dart'; // <--- NEW: Links to the Edit Screen

class AdminMenuListScreen extends StatefulWidget {
  const AdminMenuListScreen({super.key});

  @override
  State<AdminMenuListScreen> createState() => _AdminMenuListScreenState();
}

class _AdminMenuListScreenState extends State<AdminMenuListScreen> {
  // Real data from database
  List<Map<String, dynamic>> _menuItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  // Fetch data from SQLite
  Future<void> _loadMenu() async {
    final data = await DatabaseHelper().getMenuPackages();
    setState(() {
      _menuItems = data;
      _isLoading = false;
    });
  }

  // Delete item logic
  Future<void> _deleteItem(int id) async {
    await DatabaseHelper().deleteMenuPackage(id);
    _loadMenu(); // Refresh the list
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Item deleted")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A237E), // Navy Blue
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Menu Packages (Admin)", style: TextStyle(color: Color(0xFFD4AF37))), // Gold
      ),
      body: SafeArea(
        child: Column(
          children: [
            // THE LIST
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _menuItems.isEmpty
                  ? const Center(child: Text("No menu items yet."))
                  : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _menuItems.length,
                itemBuilder: (context, index) {
                  final item = _menuItems[index];

                  // CHECK: Is this a real file path (from gallery) or asset?
                  bool isLocalFile = item['imagePath'] != null && item['imagePath'].toString().contains('/');

                  return Card(
                    margin: const EdgeInsets.only(bottom: 15),
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(15),

                      // 1. SMART IMAGE DISPLAY
                      leading: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(8),
                          image: item['imagePath'] != null
                              ? DecorationImage(
                            image: isLocalFile
                                ? FileImage(File(item['imagePath'])) as ImageProvider // Load from Phone Storage
                                : AssetImage(item['imagePath']),      // Load from Assets (Default)
                            fit: BoxFit.cover,
                            onError: (e, s) => const Icon(Icons.broken_image), // Safety check
                          )
                              : null,
                        ),
                        child: item['imagePath'] == null
                            ? const Icon(Icons.fastfood, color: Colors.grey)
                            : null,
                      ),

                      title: Text(
                        item['title'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text("Price: ${item['price']}"),

                      // 2. ACTION BUTTONS (Edit & Delete)
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min, // Keeps the buttons close together
                        children: [
                          // EDIT BUTTON (Blue Pencil)
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () async {
                              // Go to Edit Screen and wait for return
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditMenuPackageScreen(item: item),
                                ),
                              );
                              _loadMenu(); // Refresh list to see changes
                            },
                          ),
                          // DELETE BUTTON (Red Trash Can)
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text("Delete Item?"),
                                  content: const Text("Are you sure you want to remove this package?"),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        _deleteItem(item['id']);
                                      },
                                      child: const Text("Delete", style: TextStyle(color: Colors.red)),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // ADD NEW ITEM BUTTON
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    // Navigate to Add Screen and wait for result
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AddMenuPackageScreen()),
                    );
                    _loadMenu(); // Refresh list when coming back
                  },
                  icon: const Icon(Icons.add),
                  label: const Text("Add new Item"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}