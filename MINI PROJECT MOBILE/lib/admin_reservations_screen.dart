import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'admin_edit_reservation_screen.dart';

class AdminReservationsScreen extends StatefulWidget {
  const AdminReservationsScreen({super.key});

  @override
  State<AdminReservationsScreen> createState() => _AdminReservationsScreenState();
}

class _AdminReservationsScreenState extends State<AdminReservationsScreen> {
  List<Map<String, dynamic>> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllBookings();
  }

  Future<void> _loadAllBookings() async {
    // Admin sees EVERYONE'S bookings
    final data = await DatabaseHelper().getAllBookings();
    setState(() {
      _bookings = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: const Color(0xFF1A237E),
          title: const Text("All Reservations", style: TextStyle(color: Color(0xFFD4AF37))),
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
              Tab(text: "Past/Cancelled"),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
          children: [
            _buildList(isUpcoming: true),
            _buildList(isUpcoming: false),
          ],
        ),
      ),
    );
  }

  Widget _buildList({required bool isUpcoming}) {
    // Filter the list
    final filtered = _bookings.where((b) {
      if (isUpcoming) return b['status'] == 'Upcoming';
      return b['status'] != 'Upcoming';
    }).toList();

    if (filtered.isEmpty) return const Center(child: Text("No reservations found."));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final item = filtered[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 15),
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(item['date'].split(' at')[0], style: const TextStyle(color: Colors.grey)), // Just the date part
                    Text("User ID: ${item['userId']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 5),
                Text(item['packageTitle'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),

                // Action Buttons [cite: 130-133]
                if (isUpcoming)
                  Row(
                    children: [
                      // ADMIN EDIT BUTTON
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            // Go to Admin Edit Screen
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AdminEditReservationScreen(booking: item),
                              ),
                            );

                            // Refresh list if changed
                            if (result == true) {
                              _loadAllBookings();
                            }
                          },
                          child: const Text("Edit Detail"),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // ADMIN CANCEL BUTTON
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Cancel Reservation?"),
                                content: const Text("As Admin, are you sure you want to cancel this user's booking?"),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context), child: const Text("No")),
                                  TextButton(
                                    onPressed: () async {
                                      Navigator.pop(context); // Close dialog
                                      // Delete from DB
                                      await DatabaseHelper().deleteBooking(item['id']);
                                      // Refresh List
                                      _loadAllBookings();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("Booking Cancelled by Admin")),
                                      );
                                    },
                                    child: const Text("Yes, Cancel", style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                          child: const Text("Cancel"),
                        ),
                      ),
                    ],
                  )
              ],
            ),
          ),
        );
      },
    );
  }
}