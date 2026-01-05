import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_helper.dart';
import 'user_edit_booking_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  // We will store the real data here
  List<Map<String, dynamic>> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  // 1. Fetch Real Data from Database
  Future<void> _loadBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('userId');

    if (userId != null) {
      final data = await DatabaseHelper().getUserBookings(userId);
      setState(() {
        _bookings = data; // <--- The real data goes here!
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter Lists
    final upcomingList = _bookings.where((b) => b['status'] == 'Upcoming').toList();
    final pastList = _bookings.where((b) => b['status'] != 'Upcoming').toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: const Color(0xFF1A237E),
          title: const Text("My Bookings", style: TextStyle(color: Color(0xFFD4AF37))),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          bottom: const TabBar(
            indicatorColor: Color(0xFFD4AF37),
            labelColor: Color(0xFFD4AF37),
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: "Upcoming"),
              Tab(text: "Past"),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
          children: [
            _buildBookingList(upcomingList), // Tab 1
            _buildBookingList(pastList),     // Tab 2
          ],
        ),
      ),
    );
  }

  // 2. The Dynamic List Builder
  Widget _buildBookingList(List<Map<String, dynamic>> bookings) {
    if (bookings.isEmpty) {
      return const Center(child: Text("No bookings found.", style: TextStyle(color: Colors.grey)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final item = bookings[index];

        // --- THIS CARD MATCHES YOUR SCREENSHOT ---
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 5, offset: const Offset(0, 3)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gold Header Image Placeholder
              Container(
                height: 100,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFECB3), // Light Gold
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Center(
                  // Try to show icon based on title
                  child: Icon(
                      item['packageTitle'].toString().toLowerCase().contains('steak')
                          ? Icons.restaurant
                          : Icons.local_dining,
                      size: 50,
                      color: const Color(0xFFA48425)
                  ),
                ),
              ),

              // Card Content
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date
                    Text(
                      item['date'],
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const SizedBox(height: 5),

                    // Title
                    Text(
                      item['packageTitle'],
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),

                    // Guests & Price
                    Text("(${item['guestCount']} Guest)"),
                    Text("Total: ${item['totalPrice']}"),
                    const SizedBox(height: 10),

                    // Status
                    Row(
                      children: [
                        const Text("Status : ", style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          item['status'],
                          style: TextStyle(
                            color: item['status'] == 'Upcoming' ? Colors.green : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // Buttons (Edit / Cancel)
                    if (item['status'] == 'Upcoming')
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // EDIT BUTTON LOGIC
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () async {
                                // Navigate to Edit Screen and wait for result
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => UserEditBookingScreen(booking: item),
                                  ),
                                );

                                // If they saved changes, refresh the list
                                if (result == true) {
                                  _loadBookings();
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              child: const Text("Edit"),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // CANCEL BUTTON LOGIC
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                // Show Confirmation Dialog
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text("Cancel Booking?"),
                                    content: const Text("Are you sure you want to cancel this reservation? This cannot be undone."),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context), // Close dialog
                                        child: const Text("No"),
                                      ),
                                      TextButton(
                                        onPressed: () async {
                                          Navigator.pop(context); // Close dialog

                                          // 1. Delete from Database
                                          await DatabaseHelper().deleteBooking(item['id']);

                                          // 2. Refresh the list to show it's gone
                                          _loadBookings();

                                          // 3. Show confirmation
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text("Booking Cancelled")),
                                          );
                                        },
                                        child: const Text("Yes, Cancel", style: TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(color: Colors.red),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              child: const Text("Cancel"),
                            ),
                          ),
                        ],
                      )
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}