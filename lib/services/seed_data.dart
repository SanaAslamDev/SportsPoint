import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> seedDemoData() async {
  final db = FirebaseFirestore.instance;
  final batch = db.batch();

  final venues = <Map<String, String>>[
    {
      'venueId': 'venue1',
      'name': 'Green Court Padel',
      'location': 'Main Boulevard',
      'description': 'Two professional padel courts with floodlights, perfect for evening matches.',
      'openingTime': '09:00',
      'closingTime': '23:00',
      'imageUrl':
      'https://images.unsplash.com/photo-1709587825152-d4ce1b2224a3?fm=jpg&q=60&w=1000&auto=format&fit=crop',
    },
    {
      'venueId': 'venue2',
      'name': 'Smash Point Arena',
      'location': 'City Sports Complex',
      'description': 'A modern single-court venue with a relaxed vibe and easy parking.',
      'openingTime': '09:00',
      'closingTime': '23:00',
      'imageUrl':
      'https://images.unsplash.com/photo-1709587824674-78db9795ecf7?fm=jpg&q=60&w=1000&auto=format&fit=crop',
    },
  ];

  final courts = <Map<String, dynamic>>[
    {'courtId': 'v1c1', 'venueId': 'venue1', 'courtName': 'Court 1', 'pricePerHour': 3000},
    {'courtId': 'v1c2', 'venueId': 'venue1', 'courtName': 'Court 2', 'pricePerHour': 3000},
    {'courtId': 'v2c1', 'venueId': 'venue2', 'courtName': 'Court 1', 'pricePerHour': 2500},
  ];

  for (final v in venues) {
    batch.set(db.collection('venues').doc(v['venueId']), v);
  }
  for (final c in courts) {
    batch.set(db.collection('courts').doc(c['courtId'] as String), c);
  }
  await batch.commit();
}