import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../app_theme.dart';
import '../widgets/venue_card.dart';
import 'venue_details_screen.dart';
import 'my_bookings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fullName = FirebaseAuth.instance.currentUser?.displayName;
    final firstName =
    (fullName == null || fullName.isEmpty) ? 'Player' : fullName.split(' ').first;

    return Scaffold(
      body: Column(
        children: [

          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 0, 12, 26),
            decoration: const BoxDecoration(
              color: AppColors.darkGreen,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Hi, $firstName',
                            style: const TextStyle(
                              color: AppColors.yellow,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'My bookings',
                          icon: const Icon(Icons.receipt_long_outlined, size: 22, color: AppColors.yellow),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.logout, size: 20, color: AppColors.cream),
                          onPressed: () => FirebaseAuth.instance.signOut(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Text(
                        'Find your next court.',
                        style: heading(30, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Choose a venue', style: heading(18)),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.collection('venues').orderBy('name').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Something went wrong'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No venues available',
                      style: TextStyle(color: AppColors.darkGreen, fontSize: 16),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  children: docs.map((doc) {
                    final venue = doc.data();
                    return VenueCard(
                      venue: venue,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => VenueDetailsScreen(venue: venue)),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}