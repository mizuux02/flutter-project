import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'database_helper.dart';

class EditMenuPackageScreen extends StatefulWidget {
  final Map<String, dynamic> item; // The item we are editing
  const EditMenuPackageScreen({super.key, required this.item});

  @override
  State<EditMenuPackageScreen> createState() => _EditMenuPackageScreenState();
}

class _EditMenuPackageScreenState extends State<EditMenuPackageScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    // Pre-fill data
    _titleController = TextEditingController(text: widget.item['title']);
    _descController = TextEditingController(text: widget.item['description']);
    _priceController = TextEditingController(text: widget.item['price'].toString().replaceAll("RM", ""));

    // Check if we have an existing image
    if (widget.item['imagePath'] != null && widget.item['imagePath'].toString().contains('/')) {
      _selectedImage = File(widget.item['imagePath']);
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final directory = await getApplicationDocumentsDirectory();
      final String fileName = path.basename(pickedFile.path);
      final String localPath = path.join(directory.path, fileName);
      final File localImage = await File(pickedFile.path).copy(localPath);
      setState(() => _selectedImage = localImage);
    }
  }

  void _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      Map<String, dynamic> updatedItem = {
        'id': widget.item['id'], // Keep ID!
        'title': _titleController.text,
        'description': _descController.text,
        'price': "RM${_priceController.text}",
        'imagePath': _selectedImage?.path ?? widget.item['imagePath'], // Use new image OR keep old one
      };

      await DatabaseHelper().updateMenuPackage(updatedItem);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Package Updated!")));
      Navigator.pop(context, true); // Go back
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Package"), backgroundColor: const Color(0xFF1A237E), foregroundColor: const Color(0xFFD4AF37)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                    image: _selectedImage != null
                        ? DecorationImage(image: FileImage(_selectedImage!), fit: BoxFit.cover)
                        : null,
                  ),
                  child: _selectedImage == null
                      ? const Center(child: Text("Tap to change image"))
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(controller: _titleController, decoration: const InputDecoration(labelText: "Name")),
              TextFormField(controller: _descController, maxLines: 3, decoration: const InputDecoration(labelText: "Description")),
              TextFormField(controller: _priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Price (RM)")),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(onPressed: _saveChanges, style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white), child: const Text("UPDATE PACKAGE")),
              ),
            ],
          ),
        ),
      ),
    );
  }
}