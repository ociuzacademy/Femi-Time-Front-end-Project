import 'dart:convert';
import 'package:femitime_project/hospital_doctor_screen/hospital_home_screen/hospital_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class HosDoctorAppointmentsPage extends StatefulWidget {
  final int doctorId;
  const HosDoctorAppointmentsPage({super.key, required this.doctorId});

  @override
  State<HosDoctorAppointmentsPage> createState() =>
      _HosDoctorAppointmentsPageState();
}

class _HosDoctorAppointmentsPageState
    extends State<HosDoctorAppointmentsPage> {
  List<dynamic> bookings = [];
  bool isLoading = true;
  String? errorText;

  @override
  void initState() {
    super.initState();
    fetchBookings();
  }

  String formatDate(String dateStr) {
    final date = DateTime.parse(dateStr);
    return DateFormat('dd-MM-yyyy').format(date);
  }

  /// ---------------- FETCH BOOKINGS ----------------
  Future<void> fetchBookings() async {
    setState(() {
      isLoading = true;
      errorText = null;
    });

    final url = Uri.parse(
      'https://wtvmgp3s-8005.inc1.devtunnels.ms/userapp/hospital/doctor/${widget.doctorId}/bookings/',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        setState(() {
          bookings = jsonDecode(response.body) as List<dynamic>;
          isLoading = false;
        });
      } else {
        setState(() {
          errorText = 'Failed to load bookings';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorText = 'Error: $e';
        isLoading = false;
      });
    }
  }

  /// ---------------- CANCEL BOOKING ----------------
  Future<void> cancelBooking(int bookingId) async {
    final url = Uri.parse(
      'https://wtvmgp3s-8005.inc1.devtunnels.ms/userapp/doctor/cancel-booking/$bookingId/${widget.doctorId}/',
    );

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"status": "cancelled"}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Cancelled")),
        );
        await fetchBookings(); // 🔥 refresh
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["error"] ?? "Error")),
        );
      }
    } catch (e) {
      debugPrint("Cancel error: $e");
    }
  }

  /// ---------------- COMPLETE BOOKING ----------------
  Future<void> completeBooking(int bookingId) async {
    final url = Uri.parse(
      'https://wtvmgp3s-8005.inc1.devtunnels.ms/userapp/doctor/complete-booking/$bookingId/${widget.doctorId}/',
    );

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"status": "completed"}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Completed")),
        );
        await fetchBookings(); // 🔥 refresh
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["error"] ?? "Error")),
        );
      }
    } catch (e) {
      debugPrint("Complete error: $e");
    }
  }

  /// ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),
      appBar: AppBar(
        title: const Text('My Appointments'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    HospaitalDocHomeScreen(doctorId: widget.doctorId),
              ),
            );
          },
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorText != null
              ? Center(child: Text(errorText!))
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: bookings.length,
                  itemBuilder: (context, index) {
                    final appoint = bookings[index];
                    final statusValue = appoint['status'];

                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// Patient Name
                            Text(
                              "${(index + 1).toString().padLeft(2, '0')}. ${appoint['user_name'] ?? 'Unknown'}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 10),

                            /// Date & Time
                            Row(
                              children: [
                                const Icon(Icons.calendar_today,
                                    size: 18, color: Color(0xFF06857B)),
                                const SizedBox(width: 6),
                                Text(formatDate(appoint['date'])),
                                const SizedBox(width: 18),
                                const Icon(Icons.access_time_filled,
                                    size: 18, color: Color(0xFF06857B)),
                                const SizedBox(width: 6),
                                Text(appoint['time'] ?? ''),
                              ],
                            ),
                            const SizedBox(height: 12),

                            /// STATUS SECTION
                            if (statusValue == 'completed')
                              Text(
                                "Completed",
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            else if (statusValue ==
                                    'cancelled_by_doctor' ||
                                statusValue == 'cancelled_by_user')
                              Text(
                                "Cancelled",
                                style: TextStyle(
                                  color: Colors.red.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            else
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton(
                                    onPressed: () =>
                                        cancelBooking(appoint['id']),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.red,
                                      side: const BorderSide(
                                          color: Colors.red),
                                    ),
                                    child: const Text("Cancel"),
                                  ),
                                  const SizedBox(width: 10),
                                  ElevatedButton(
                                    onPressed: () =>
                                        completeBooking(appoint['id']),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          const Color(0xFF06857B),
                                    ),
                                    child: const Text("Complete"),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
