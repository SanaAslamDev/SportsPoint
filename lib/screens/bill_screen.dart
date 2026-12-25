import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../app_theme.dart';

class BillScreen extends StatelessWidget {
  final Map<String, dynamic> booking;

  const BillScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final cancelled = booking['bookingStatus'] == 'cancelled';
    final id = (booking['bookingId'] as String).substring(0, 8).toUpperCase();
    final hrs = (booking['hours'] as num?)?.toInt() ?? 1;
    final hoursLabel = hrs == 1 ? '1 hour' : '$hrs hours';
    final date = DateFormat('EEEE, d MMMM yyyy').format(DateTime.parse(booking['date']));
    final created = booking['createdAt'];
    final bookedOn = created is Timestamp
        ? DateFormat('d MMM yyyy, h:mm a').format(created.toDate())
        : '';

    return Scaffold(
      body: Column(
        children: [

          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
            decoration: const BoxDecoration(
              color: AppColors.darkGreen,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Container(
                    height: 56,
                    width: 56,
                    decoration: BoxDecoration(
                      color: cancelled ? AppColors.red : AppColors.yellow,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      cancelled ? Icons.close : Icons.check,
                      size: 32,
                      color: cancelled ? Colors.white : AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    cancelled ? 'Booking cancelled' : 'Booking confirmed',
                    style: heading(28, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  const Text('Here is your bill', style: TextStyle(color: AppColors.cream)),
                ],
              ),
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDFBF3),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE6E1CC)),
                  ),
                  child: Column(
                    children: [
                      _row('Booking ID', '#$id'),
                      _row('Customer', booking['customerName'] ?? ''),
                      _row('Venue', booking['venueName'] ?? ''),
                      _row('Court', booking['courtName'] ?? ''),
                      _row('Date', date),
                      _row('Time', '${booking['startTime']} – ${booking['endTime']}'),
                      _row('Duration', hoursLabel),
                      _row('Booked on', bookedOn),
                      const SizedBox(height: 8),
                      const _DashedLine(),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total', style: heading(18)),
                          Text('Rs ${booking['price']}', style: heading(24, color: AppColors.red)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: cancelled ? AppColors.red : AppColors.green,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          (booking['bookingStatus'] as String).toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: SafeArea(
          top: false,
          child: ElevatedButton(
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
            child: const Text('Back to home'),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF5C7A5A), fontSize: 13)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.darkGreen,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 8).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
                (_) => const SizedBox(
              width: 4,
              height: 1.5,
              child: ColoredBox(color: Color(0xFFD5CFB5)),
            ),
          ),
        );
      },
    );
  }
}