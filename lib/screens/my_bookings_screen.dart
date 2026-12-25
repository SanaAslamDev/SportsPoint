import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../app_theme.dart';
import '../widgets/court_icon.dart';
import 'bill_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  bool showUpcoming = true;

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  DateTime startOf(Map<String, dynamic> b) =>
      DateTime.parse('${b['date']} ${b['startTime']}:00');

  bool isUpcoming(Map<String, dynamic> b) =>
      b['bookingStatus'] == 'confirmed' && startOf(b).isAfter(DateTime.now());


  Future<void> cancelBooking(Map<String, dynamic> b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel booking?'),
        content: Text(
          '${b['courtName']} · ${b['date']} · ${b['startTime']} – ${b['endTime']}\n\nThis time will become available again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel booking', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final db = FirebaseFirestore.instance;
    final bookingRef = db.collection('bookings').doc(b['bookingId']);


    final count = (b['hours'] as num?)?.toInt() ?? 1;
    final startHour = int.parse((b['startTime'] as String).split(':')[0]);
    final slotRefs = [
      for (int i = 0; i < count; i++)
        db.collection('slots').doc(
          '${b['courtId']}_${b['date']}_${(startHour + i).toString().padLeft(2, '0')}:00',
        ),
    ];

    try {
      await db.runTransaction((tx) async {
        final snap = await tx.get(bookingRef);
        if (!snap.exists || snap.data()!['bookingStatus'] != 'confirmed') return;
        tx.update(bookingRef, {'bookingStatus': 'cancelled'});
        for (final ref in slotRefs) {
          tx.delete(ref);
        }
      }, timeout: const Duration(seconds: 15));
      if (mounted) showMessage('Booking cancelled');
    } catch (e) {
      if (mounted) showMessage('Could not cancel. Please check your internet and try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      body: Column(
        children: [

          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(8, 0, 24, 24),
            decoration: const BoxDecoration(
              color: AppColors.darkGreen,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppColors.cream),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Text('My bookings', style: heading(30, color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
            child: Row(
              children: [
                _tab('Upcoming', showUpcoming, () => setState(() => showUpcoming = true)),
                const SizedBox(width: 10),
                _tab('Previous', !showUpcoming, () => setState(() => showUpcoming = false)),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('bookings')
                  .where('userId', isEqualTo: uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Something went wrong'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final all = snapshot.data!.docs.map((d) => d.data()).toList();
                final list = all.where((b) => isUpcoming(b) == showUpcoming).toList()
                  ..sort((a, b) => showUpcoming
                      ? startOf(a).compareTo(startOf(b)) // pehle wali booking upar
                      : startOf(b).compareTo(startOf(a))); // taaza purani upar

                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      showUpcoming ? 'No upcoming bookings' : 'No previous bookings',
                      style: const TextStyle(color: AppColors.darkGreen, fontSize: 15),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    for (final b in list)
                      _BookingTile(
                        booking: b,
                        upcoming: showUpcoming,
                        onOpen: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => BillScreen(booking: b)),
                        ),
                        onCancel: () => cancelBooking(b),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tab(String text, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.darkGreen : const Color(0xFFFDFBF3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.darkGreen : const Color(0xFFE6E1CC)),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.darkGreen,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _BookingTile extends StatelessWidget {
  final Map<String, dynamic> booking;
  final bool upcoming;
  final VoidCallback onOpen;
  final VoidCallback onCancel;

  const _BookingTile({
    required this.booking,
    required this.upcoming,
    required this.onOpen,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final cancelled = booking['bookingStatus'] == 'cancelled';
    final label = cancelled ? 'CANCELLED' : (upcoming ? 'CONFIRMED' : 'COMPLETED');
    final color = cancelled
        ? AppColors.red
        : (upcoming ? AppColors.green : const Color(0xFF7A8A78));
    final date = DateFormat('EEE, d MMM yyyy').format(DateTime.parse(booking['date']));

    return GestureDetector(
      onTap: onOpen,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFDFBF3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE6E1CC)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const CourtIcon(size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(booking['venueName'] ?? '', style: heading(16)),
                      const SizedBox(height: 2),
                      Text(
                        booking['courtName'] ?? '',
                        style: const TextStyle(color: AppColors.darkGreen, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 15, color: AppColors.red),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    date,
                    style: const TextStyle(color: AppColors.darkGreen, fontSize: 13),
                  ),
                ),
                const Icon(Icons.access_time, size: 15, color: AppColors.red),
                const SizedBox(width: 6),
                Text(
                  '${booking['startTime']} – ${booking['endTime']}',
                  style: const TextStyle(color: AppColors.darkGreen, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('Rs ${booking['price']}', style: heading(16, color: AppColors.red)),
                const Spacer(),
                if (upcoming)
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.red,
                      side: const BorderSide(color: AppColors.red),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: onCancel,
                    child: const Text('Cancel'),
                  )
                else
                  const Text(
                    'View bill  →',
                    style: TextStyle(color: AppColors.darkGreen, fontWeight: FontWeight.w600, fontSize: 13),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}