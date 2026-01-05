import 'package:flutter/material.dart';
import 'database_helper.dart';

class UserEditBookingScreen extends StatefulWidget {
  final Map<String, dynamic> booking; // We pass the existing booking here

  const UserEditBookingScreen({super.key, required this.booking});

  @override
  State<UserEditBookingScreen> createState() => _UserEditBookingScreenState();
}

class _UserEditBookingScreenState extends State<UserEditBookingScreen> {
  late TextEditingController _dateController; // Simple text input for now to keep it safe
  late int _guestCount;
  late double _basePrice; // We need to remember the price per person

  @override
  void initState() {
    super.initState();
    // 1. Pre-fill data from the existing booking
    _dateController = TextEditingController(text: widget.booking['date']); // e.g., "25/12/2025 at 8:00 PM"
    _guestCount = widget.booking['guestCount'];

    // Reverse engineer the base price (Total / Guests) so we can recalculate later
    // Example: "RM 1000" -> 1000.0
    double total = double.tryParse(widget.booking['totalPrice'].replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    if (_guestCount > 0) {
      _basePrice = total / _guestCount;
    } else {
      _basePrice = 50.0; // Fallback
    }
  }

  // Calculate new total
  String get _newTotal {
    return "RM ${(_basePrice * _guestCount).toStringAsFixed(0)}";
  }

  void _saveChanges() async {
    // 1. Create updated map
    Map<String, dynamic> updatedBooking = {
      'id': widget.booking['id'], // CRITICAL: Keep the same ID!
      'userId': widget.booking['userId'],
      'customerName': widget.booking['customerName'],
      'packageTitle': widget.booking['packageTitle'],
      'date': _dateController.text,
      'guestCount': _guestCount,
      'totalPrice': _newTotal,
      'status': 'Upcoming',
      'bookingTime': widget.booking['bookingTime'],
    };

    // 2. Update Database
    await DatabaseHelper().updateBooking(updatedBooking);

    // 3. Go Back
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Booking Updated!")));
    Navigator.pop(context, true); // "true" tells the previous screen to refresh
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Booking"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Package: ${widget.booking['packageTitle']}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // EDIT DATE
            const Text("Event Date & Time:", style: TextStyle(fontWeight: FontWeight.bold)),
            TextField(
              controller: _dateController,
              decoration: const InputDecoration(
                hintText: "DD/MM/YYYY at HH:MM PM",
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
            ),
            const SizedBox(height: 20),

            // EDIT GUEST COUNT
            const Text("Guest Count:", style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () {
                    if (_guestCount > 1) setState(() => _guestCount--);
                  },
                ),
                Text("$_guestCount", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () {
                    setState(() => _guestCount++);
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            // SHOW NEW PRICE
            Container(
              padding: const EdgeInsets.all(15),
              color: Colors.grey[100],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("New Total:", style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(_newTotal, style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const Spacer(),

            // SAVE BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveChanges,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                child: const Text("SAVE CHANGES", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}