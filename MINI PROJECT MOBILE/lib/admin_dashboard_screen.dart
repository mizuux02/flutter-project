import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_helper.dart';
import 'login_screen.dart';
import 'admin_menu_list_screen.dart'; // We will build these next!
import 'admin_reservations_screen.dart';
import 'admin_user_list_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  // Variables to hold the real data
  int _todayCount = 0;
  double _todayRevenue = 0.0;
  List<Map<String, dynamic>> _recentActivity = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  // 1. THE BRAIN: Fetch Real Stats from Database
  Future<void> _loadDashboardData() async {
    final allBookings = await DatabaseHelper().getAllBookings();

    // Get Today's Date String (e.g., "25/12/2025")
    // Note: In a real app, we check exact timestamps.
    // For this prototype, we just count EVERYTHING as "Today" or simple logic.
    // To keep it simple for your demo, we will calculate totals from ALL upcoming bookings.

    int count = 0;
    double revenue = 0.0;
    List<Map<String, dynamic>> recent = [];

    for (var booking in allBookings) {
      // Calculate Stats (Count & Revenue)
      if (booking['status'] == 'Upcoming') {
        count++;
        // Parse "RM 1000" -> 1000.0
        String priceClean = booking['totalPrice'].toString().replaceAll(RegExp(r'[^0-9.]'), '');
        revenue += double.tryParse(priceClean) ?? 0.0;
      }
    }

    // Get top 5 recent bookings for "Recent Activity"
    recent = allBookings.take(5).toList();

    setState(() {
      _todayCount = count;
      _todayRevenue = revenue;
      _recentActivity = recent;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A237E),
        title: const Text("Admin Dashboard", style: TextStyle(color: Color(0xFFD4AF37))),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              // Logout Logic
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if(!mounted) return;
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen())
              );
            },
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView( // Allow scrolling on small screens
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 2. TODAY'S OVERVIEW [cite: 88]
            const Text("Today's Overview", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Row(
              children: [
                // Count Card [cite: 89]
                Expanded(child: _buildStatCard("Bookings", "$_todayCount", Colors.blue[100]!, Icons.bookmark)),
                const SizedBox(width: 15),
                // Revenue Card [cite: 90]
                Expanded(child: _buildStatCard("Revenue", "RM${_todayRevenue.toStringAsFixed(0)}", Colors.green[100]!, Icons.attach_money)),
              ],
            ),
            const SizedBox(height: 30),

            // 3. QUICK ACTIONS [cite: 91]
            const Text("Quick Action", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            _buildActionButton(
                "Manage Menu Packages",
                Icons.restaurant_menu,
                    () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminMenuListScreen()))
            ),
            _buildActionButton(
                "View All Reservations",
                Icons.calendar_today,
                    () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminReservationsScreen()))
            ),
            _buildActionButton(
                "Manage Users",
                Icons.people,
                    () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminUserListScreen()))
            ),
            const SizedBox(height: 30),

            // 4. RECENT ACTIVITY [cite: 96]
            const Text("Recent Activity", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            _buildRecentActivityList(),
          ],
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 30, color: Colors.black54),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey[300], // Grey buttons from wireframe [cite: 93-95]
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivityList() {
    if (_recentActivity.isEmpty) {
      return const Text("No recent activity.", style: TextStyle(color: Colors.grey));
    }

    return Column(
      children: _recentActivity.map((item) {
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(
            backgroundColor: Colors.grey,
            child: Icon(Icons.person, color: Colors.white),
          ),
          title: Text("${item['customerName']} booked ${item['packageTitle']}"), // [cite: 97]
          subtitle: Text("Date: ${item['date']}"), // Showing event date
          // In a real app, you would calculate "2 mins ago" using item['bookingTime']
        );
      }).toList(),
    );
  }
}