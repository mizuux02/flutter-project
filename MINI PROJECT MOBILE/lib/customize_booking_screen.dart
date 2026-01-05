import 'package:flutter/material.dart';
import 'confirm_booking_screen.dart';

class CustomizeBookingScreen extends StatefulWidget {
  // 1. Receive Data from Details Screen
  final String packageTitle;
  final double basePrice; // e.g. 50.0

  const CustomizeBookingScreen({
    super.key,
    required this.packageTitle,
    required this.basePrice,
  });

  @override
  State<CustomizeBookingScreen> createState() => _CustomizeBookingScreenState();
}

class _CustomizeBookingScreenState extends State<CustomizeBookingScreen> {
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _guestCount = 20;

  // Add-ons
  bool _liveMusic = false;
  bool _vipDecor = false;
  bool _photographer = false;

  // 2. Real-time Price Calculation
  double _calculateTotal() {
    double total = widget.basePrice * _guestCount;

    // Add extra costs for add-ons (Example pricing)
    if (_liveMusic) total += 200;
    if (_vipDecor) total += 300;
    if (_photographer) total += 150;

    return total;
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Customize Booking", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Dynamic Title
                    Text(
                      "Package: ${widget.packageTitle}",
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
                    ),
                    const SizedBox(height: 20),

                    // 1. EVENT DETAILS
                    const Text("1. Event Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),

                    ListTile(
                      title: Text(_selectedDate == null
                          ? "Select Date"
                          : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}"),
                      trailing: const Icon(Icons.calendar_today),
                      tileColor: Colors.grey[100],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      onTap: () => _selectDate(context),
                    ),
                    const SizedBox(height: 10),

                    ListTile(
                      title: Text(_selectedTime == null
                          ? "Select Time"
                          : _selectedTime!.format(context)),
                      trailing: const Icon(Icons.access_time),
                      tileColor: Colors.grey[100],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      onTap: () => _selectTime(context),
                    ),
                    const SizedBox(height: 30),

                    // 2. GUEST COUNT
                    const Text("2. Guest Count", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Number of Guest", style: TextStyle(fontSize: 16)),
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
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // 3. ADD-ONS
                    const Text("3. Add-Ons", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    CheckboxListTile(
                      title: const Text("Live Music (+RM200)"),
                      value: _liveMusic,
                      onChanged: (val) => setState(() => _liveMusic = val!),
                    ),
                    CheckboxListTile(
                      title: const Text("VIP Decor (+RM300)"),
                      value: _vipDecor,
                      onChanged: (val) => setState(() => _vipDecor = val!),
                    ),
                    CheckboxListTile(
                      title: const Text("Photographer (+RM150)"),
                      value: _photographer,
                      onChanged: (val) => setState(() => _photographer = val!),
                    ),
                  ],
                ),
              ),
            ),

            // BOTTOM SUMMARY
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, -5)),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      // Display calculated total
                      Text(
                        "RM ${_calculateTotal().toStringAsFixed(0)}",
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_selectedDate == null || _selectedTime == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Please select a date and time!")),
                          );
                          return;
                        }

                        // 3. Pass Correct Data to Next Screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ConfirmBookingScreen(
                              packageTitle: widget.packageTitle,
                              date: "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}", // String
                              time: _selectedTime!.format(context), // String
                              guestCount: _guestCount,
                              totalPrice: _calculateTotal(), // Double
                            ),
                          ),
                        );
                      },
                      child: const Text("REVIEW & CONFIRM"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}