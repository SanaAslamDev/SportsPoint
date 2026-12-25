import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../app_theme.dart';
import 'bill_screen.dart';

class BookingScreen extends StatefulWidget {
  final Map<String, dynamic> venue;
  final Map<String, dynamic> court;

  const BookingScreen({super.key, required this.venue, required this.court});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const maxHours = 4;

  late final List<DateTime> days;
  late DateTime selectedDate;
  List<int> selectedHours = [];
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();

    days = List.generate(7, (i) => DateTime(now.year, now.month, now.day + i));
    selectedDate = days.first;
  }

  String get dateKey => DateFormat('yyyy-MM-dd').format(selectedDate);

  String two(int n) => n.toString().padLeft(2, '0');

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  int get openHour => int.parse((widget.venue['openingTime'] as String).split(':')[0]);
  int get closeHour => int.parse((widget.venue['closingTime'] as String).split(':')[0]);
  int get pricePerHour => (widget.court['pricePerHour'] as num).toInt();


  bool isPast(int hour) {
    final start = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, hour);
    return start.isBefore(DateTime.now());
  }


  void toggleHour(int hour) {
    var next = List<int>.from(selectedHours);

    if (next.contains(hour)) {
      if (hour == next.first || hour == next.last) {
        next.remove(hour);
      } else {
        next = [hour];
      }
    } else if (next.isEmpty) {
      next = [hour];
    } else if (hour == next.last + 1 || hour == next.first - 1) {
      if (next.length >= maxHours) {
        showMessage('You can book up to $maxHours hours at a time');
        return;
      }
      next = hour > next.last ? [...next, hour] : [hour, ...next];
    } else {
      next = [hour];
    }

    setState(() => selectedHours = next);
  }


  Future<void> confirmBooking() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || selectedHours.isEmpty) return;

    final startHour = selectedHours.first;
    final duration = selectedHours.length;
    if (selectedHours.any(isPast)) {
      showMessage('Please choose a valid time');
      return;
    }

    setState(() => saving = true);

    final db = FirebaseFirestore.instance;
    final courtId = widget.court['courtId'] as String;
    final bookingRef = db.collection('bookings').doc();
    final name = user.displayName;


    final slotRefs = [
      for (final h in selectedHours)
        db.collection('slots').doc('${courtId}_${dateKey}_${two(h)}:00'),
    ];

    final booking = <String, dynamic>{
      'bookingId': bookingRef.id,
      'userId': user.uid,
      'customerName': (name == null || name.isEmpty) ? 'Customer' : name,
      'venueId': widget.venue['venueId'],
      'venueName': widget.venue['name'],
      'courtId': courtId,
      'courtName': widget.court['courtName'],
      'date': dateKey,
      'startTime': '${two(startHour)}:00',
      'endTime': '${two(startHour + duration)}:00',
      'hours': duration,
      'price': pricePerHour * duration,
      'bookingStatus': 'confirmed',
      'createdAt': Timestamp.now(),
    };

    try {
      var taken = false;
      await db.runTransaction((tx) async {
        taken = false;

        for (final ref in slotRefs) {
          final snap = await tx.get(ref);
          if (snap.exists) taken = true;
        }
        if (taken) return;


        for (final h in selectedHours) {
          tx.set(db.collection('slots').doc('${courtId}_${dateKey}_${two(h)}:00'), {
            'courtId': courtId,
            'date': dateKey,
            'startTime': '${two(h)}:00',
            'bookingId': bookingRef.id,
          });
        }
        tx.set(bookingRef, booking);
      }, timeout: const Duration(seconds: 15));

      if (!mounted) return;
      if (taken) {
        showMessage('Sorry, a selected time was just booked. Please choose again.');
        setState(() {
          selectedHours = [];
          saving = false;
        });
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => BillScreen(booking: booking)),
      );
    } catch (e) {
      if (!mounted) return;
      showMessage('Booking failed. Please check your internet and try again.');
      setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header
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
                        Text(widget.court['courtName'] ?? '', style: heading(30, color: Colors.white)),
                        const SizedBox(height: 6),
                        Text(widget.venue['name'] ?? '', style: const TextStyle(color: AppColors.yellow)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text('Select date', style: heading(18)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 84,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: days.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, i) => _dateChip(days[i]),
                  ),
                ),
                const SizedBox(height: 28),
                Text('Select time', style: heading(18)),
                const SizedBox(height: 6),
                Text(
                  'Tap one or more hours in a row (up to $maxHours).',
                  style: const TextStyle(color: AppColors.darkGreen, fontSize: 13),
                ),
                const SizedBox(height: 12),
                _legend(),
                const SizedBox(height: 16),
                _slots(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _bottomBar(),
    );
  }

  Widget _dateChip(DateTime d) {
    final selected = d == selectedDate;
    final textColor = selected ? AppColors.cream : AppColors.darkGreen;
    return GestureDetector(
      onTap: () => setState(() {
        selectedDate = d;
        selectedHours = []; // date badli to slots dobara chunne hain
      }),
      child: Container(
        width: 62,
        decoration: BoxDecoration(
          color: selected ? AppColors.darkGreen : const Color(0xFFFDFBF3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? AppColors.darkGreen : const Color(0xFFE6E1CC)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(DateFormat('EEE').format(d), style: TextStyle(color: textColor, fontSize: 12)),
            const SizedBox(height: 4),
            Text(d.day.toString(), style: heading(20, color: selected ? AppColors.yellow : AppColors.darkGreen)),
            const SizedBox(height: 2),
            Text(DateFormat('MMM').format(d), style: TextStyle(color: textColor, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _legend() {
    Widget item(Color fill, Color border, String text) {
      return Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: border),
            ),
          ),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(color: AppColors.darkGreen, fontSize: 12)),
        ],
      );
    }

    return Row(
      children: [
        item(const Color(0xFFFDFBF3), AppColors.green, 'Available'),
        const SizedBox(width: 16),
        item(AppColors.red, AppColors.red, 'Selected'),
        const SizedBox(width: 16),
        item(const Color(0xFFEFEBDD), const Color(0xFFE6E1CC), 'Unavailable'),
      ],
    );
  }


  Widget _slots() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('slots')
          .where('courtId', isEqualTo: widget.court['courtId'])
          .where('date', isEqualTo: dateKey)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Something went wrong');
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final booked = snapshot.data!.docs.map((d) => d.data()['startTime'] as String).toSet();
        final width = (MediaQuery.of(context).size.width - 48 - 10) / 2;

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (int h = openHour; h < closeHour; h++) _slotChip(h, booked, width),
          ],
        );
      },
    );
  }

  Widget _slotChip(int hour, Set<String> booked, double width) {
    final start = '${two(hour)}:00';
    final label = '$start – ${two(hour + 1)}:00';
    final isBooked = booked.contains(start);
    final available = !isBooked && !isPast(hour);
    final selected = selectedHours.contains(hour) && available;

    Color bg = const Color(0xFFFDFBF3);
    Color border = AppColors.green;
    Color text = AppColors.darkGreen;
    if (selected) {
      bg = AppColors.red;
      border = AppColors.red;
      text = Colors.white;
    } else if (!available) {
      bg = const Color(0xFFEFEBDD);
      border = const Color(0xFFE6E1CC);
      text = const Color(0xFF9AA39A);
    }

    return GestureDetector(
      onTap: available ? () => toggleHour(hour) : null,
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: text,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            decoration: isBooked ? TextDecoration.lineThrough : null,
          ),
        ),
      ),
    );
  }

  Widget _bottomBar() {
    final count = selectedHours.length;
    final summary = count == 0
        ? 'Select one or more hours'
        : '${DateFormat('EEE, d MMM').format(selectedDate)} · ${two(selectedHours.first)}:00 – ${two(selectedHours.last + 1)}:00 · ${count == 1 ? '1 hr' : '$count hrs'}';

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
      decoration: const BoxDecoration(
        color: Color(0xFFFDFBF3),
        border: Border(top: BorderSide(color: Color(0xFFE6E1CC))),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    summary,
                    style: const TextStyle(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                Text(
                  count == 0 ? 'Rs $pricePerHour / hr' : 'Rs ${pricePerHour * count}',
                  style: heading(20, color: AppColors.red),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                disabledBackgroundColor: count == 0 ? const Color(0xFFC9B6B0) : AppColors.red,
              ),
              onPressed: (count == 0 || saving) ? null : confirmBooking,
              child: saving
                  ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
                  : const Text('Confirm booking'),
            ),
          ],
        ),
      ),
    );
  }
}