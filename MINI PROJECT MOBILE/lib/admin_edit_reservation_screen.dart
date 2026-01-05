import 'package:flutter/material.dart';
import 'database_helper.dart';

class AdminEditReservationScreen extends StatefulWidget {
  final Map<String, dynamic> booking;

  const AdminEditReservationScreen({super.key, required this.booking});

  @override
  State<AdminEditReservationScreen> createState() => _AdminEditReservationScreenState();
}

class _AdminEditReservationScreenState extends State<AdminEditReservationScreen> {
  late TextEditingController _dateController;
  late TextEditingController _priceController; // Admin can edit this manually!
  late int _guestCount;

  @override
  void initState() {
    super.initState();
    // Pre-fill data
    _dateController = TextEditingController(text: widget.booking['date']);
    _guestCount = widget.booking['guestCount'];

    // Pre-fill price (Strip "RM " so it's just numbers)
    String cleanPrice = widget.booking['totalPrice'].toString().replaceAll("RM ", "");
    _priceController = TextEditingController(text: cleanPrice);
  }

  void _saveAdminChanges() async {
    // 1. Prepare updated data
    Map<String, dynamic> updatedBooking = {
      'id': widget.booking['id'], // Keep same ID
      'userId': widget.booking['userId'],
      'customerName': widget.booking['customerName'],
      'packageTitle': widget.booking['packageTitle'], // Admin can't change package type in this version, only details
      'date': _dateController.text,
      'guestCount': _guestCount,
      'totalPrice': "RM ${_priceController.text}", // Use the manual override price
      'status': 'Upcoming', // Or 'Confirmed'
      'bookingTime': widget.booking['bookingTime'],
    };

    // 2. Update Database
    await DatabaseHelper().updateBooking(updatedBooking);

    // 3. Go Back
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Booking Updated by Admin")));
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Reservation (Admin)"),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: const Color(0xFFD4AF37),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // CUSTOMER INFO (Read Only)
            const Text("Customer Name", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.grey[200],
              child: Text(widget.booking['customerName'] ?? "Unknown", style: const TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 20),

            // PACKAGE INFO (Read Only)
            const Text("Package Details", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.grey[200],
              child: Text(widget.booking['packageTitle'], style: const TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 20),

            // EDIT DATE
            const Text("Event Date:", style: TextStyle(fontWeight: FontWeight.bold)),
            TextField(
              controller: _dateController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
            ),
            const SizedBox(height: 20),

            // EDIT GUEST COUNT
            const Text("Guest Count", style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () { if(_guestCount > 1) setState(() => _guestCount--); },
                ),
                Text("$_guestCount", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () { setState(() => _guestCount++); },
                ),
              ],
            ),
            const SizedBox(height: 20),

            // MANUAL PRICE OVERRIDE [Wireframe Source: 155]
            const Text("Manual Price Override (RM)", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
            const SizedBox(height: 5),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixText: "RM ",
              ),
            ),
            const Text("Admin can override the final price here.", style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 40),

            // UPDATE BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveAdminChanges,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
                child: const Text("UPDATE BOOKING"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}