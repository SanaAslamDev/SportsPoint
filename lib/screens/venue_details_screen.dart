import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../app_theme.dart';
import '../widgets/court_icon.dart';
import 'booking_screen.dart';

class VenueDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> venue;

  const VenueDetailsScreen({super.key, required this.venue});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [

          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(8, 0, 24, 28),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(venue['name'] ?? '', style: heading(30, color: Colors.white)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 18, color: AppColors.yellow),
                            const SizedBox(width: 6),
                            Text(venue['location'] ?? '', style: const TextStyle(color: AppColors.cream)),
                            const SizedBox(width: 16),
                            const Icon(Icons.access_time, size: 18, color: AppColors.yellow),
                            const SizedBox(width: 6),
                            Text(
                              '${venue['openingTime']} – ${venue['closingTime']}',
                              style: const TextStyle(color: AppColors.cream),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('courts')
                  .where('venueId', isEqualTo: venue['venueId'])
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Something went wrong'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final courts = snapshot.data!.docs.map((d) => d.data()).toList()
                  ..sort((a, b) => (a['courtName'] as String).compareTo(b['courtName'] as String));

                return ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(
                      venue['description'] ?? '',
                      style: const TextStyle(color: AppColors.darkGreen, height: 1.5),
                    ),
                    const SizedBox(height: 24),
                    Text('Courts', style: heading(24)),
                    const SizedBox(height: 14),
                    for (final court in courts) _CourtTile(venue: venue, court: court),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CourtTile extends StatelessWidget {
  final Map<String, dynamic> venue;
  final Map<String, dynamic> court;

  const _CourtTile({required this.venue, required this.court});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFBF3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6E1CC)),
      ),
      child: Row(
        children: [
          const CourtIcon(size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(court['courtName'] ?? '', style: heading(18)),
                const SizedBox(height: 4),
                Text(
                  'Rs ${court['pricePerHour']} / hour',
                  style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 44)),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BookingScreen(venue: venue, court: court)),
            ),
            child: const Text('Book'),
          ),
        ],
      ),
    );
  }
}