import 'package:flutter/material.dart';
import '../app_theme.dart';


class AuthHeader extends StatelessWidget {
  final String title;
  const AuthHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
      decoration: const BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Text('SportsPoint', style: heading(22, color: AppColors.yellow)),
            const SizedBox(height: 22),
            Text(title, style: heading(38, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}