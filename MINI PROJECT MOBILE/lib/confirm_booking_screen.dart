import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_helper.dart';
import 'menu_screen.dart'; // Needed to redirect home after booking

class ConfirmBookingScreen extends StatelessWidget {
  // 1. These variables must match what CustomizeBookingScreen sends!
  final String packageTitle;
  final String date;
  final String time;
  final int guestCount;
  final double totalPrice;

  const ConfirmBookingScreen({
    super.key,
    required this.packageTitle,
    required this.date,
    required this.time,
    required this.guestCount,
    required this.totalPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Confirm Reservation", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Booking Summary",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // 1. EVENT DETAILS CARD
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("1. Event Details", style: TextStyle(color: Colors.grey, fontSize: 16)),
                    const SizedBox(height: 15),
                    _buildSummaryRow("Package:", packageTitle),
                    _buildSummaryRow("Date:", date),
                    _buildSummaryRow("Time:", time),
                    _buildSummaryRow("Guest:", "$guestCount pax"),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 2. PRICE BREAKDOWN
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("2. Breakdown", style: TextStyle(color: Colors.grey, fontSize: 16)),
                    const SizedBox(height: 15),
                    _buildSummaryRow("Grand Total:", "RM ${totalPrice.toStringAsFixed(0)}", isBold: true),
                  ],
                ),
              ),

              const Spacer(),

              // 3. CONFIRM BUTTON
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    _saveBookingToDatabase(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("CONFIRM BOOKING", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget for text rows
  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? Colors.green : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // --- THE DATABASE LOGIC ---
  void _saveBookingToDatabase(BuildContext context) async {
    // 1. Get User Info from Session
    final prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('userId');
    final String? userName = prefs.getString('userName') ?? "Unknown";

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error: User not found!")));
      return;
    }

    // 2. Create the Booking Data Map
    Map<String, dynamic> newBooking = {
      'userId': userId,
      'customerName': userName,
      'packageTitle': packageTitle,
      'date': "$date at $time", // Combine Date & Time
      'guestCount': guestCount,
      'totalPrice': "RM ${totalPrice.toStringAsFixed(0)}",
      'status': 'Upcoming',     // Default status
      'bookingTime': DateTime.now().toIso8601String(), // Needed for Admin "Recent Activity"
    };

    // 3. Save to Database
    await DatabaseHelper().createBooking(newBooking);

    // 4. Show Success & Redirect
    if (!context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false, // User must click OK
      builder: (context) => AlertDialog(
        title: const Text("Success!"),
        content: const Text("Your booking has been placed successfully."),
        actions: [
          TextButton(
            onPressed: () {
              // Go back to Menu (Clear history)
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const MenuScreen()),
                    (route) => false,
              );
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }
}