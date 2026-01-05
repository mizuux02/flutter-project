import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'database_helper.dart';

class AddMenuPackageScreen extends StatefulWidget {
  const AddMenuPackageScreen({super.key});

  @override
  State<AddMenuPackageScreen> createState() => _AddMenuPackageScreenState();
}

class _AddMenuPackageScreenState extends State<AddMenuPackageScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  // Variable to hold the image file
  File? _selectedImage;

  // Function to Pick Image
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    // Pick from gallery
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      // 1. Get the app's local storage directory
      final directory = await getApplicationDocumentsDirectory();
      // 2. Create a new path for the image
      final String fileName = path.basename(pickedFile.path);
      final String localPath = path.join(directory.path, fileName);

      // 3. Copy the image to our app's storage (So it stays even if user deletes original)
      final File localImage = await File(pickedFile.path).copy(localPath);

      setState(() {
        _selectedImage = localImage;
      });
    }
  }

  void _savePackage() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedImage == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select an image!")));
        return;
      }

      Map<String, dynamic> newItem = {
        'title': _titleController.text,
        'description': _descController.text,
        'price': "RM${_priceController.text}",
        'imagePath': _selectedImage!.path, // Save the PATH, not the image itself
      };

      await DatabaseHelper().database.then((db) {
        db.insert('menu', newItem);
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Package Added!")));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Add Menu Package"), backgroundColor: const Color(0xFF1A237E), foregroundColor: const Color(0xFFD4AF37)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // IMAGE PICKER
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade400),
                    image: _selectedImage != null
                        ? DecorationImage(image: FileImage(_selectedImage!), fit: BoxFit.cover)
                        : null,
                  ),
                  child: _selectedImage == null
                      ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                      SizedBox(height: 10),
                      Text("Tap to upload image", style: TextStyle(color: Colors.grey)),
                    ],
                  )
                      : null,
                ),
              ),
              const SizedBox(height: 20),

              // TEXT FIELDS
              const Text("Package Name:", style: TextStyle(fontWeight: FontWeight.bold)),
              TextFormField(controller: _titleController, validator: (v) => v!.isEmpty ? "Required" : null),
              const SizedBox(height: 15),

              const Text("Description:", style: TextStyle(fontWeight: FontWeight.bold)),
              TextFormField(controller: _descController, maxLines: 3, validator: (v) => v!.isEmpty ? "Required" : null),
              const SizedBox(height: 15),

              const Text("Base Price (RM):", style: TextStyle(fontWeight: FontWeight.bold)),
              TextFormField(controller: _priceController, keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? "Required" : null),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _savePackage,
                  icon: const Icon(Icons.save),
                  label: const Text("Save Package"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}