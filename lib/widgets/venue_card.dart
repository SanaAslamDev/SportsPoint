import 'package:flutter/material.dart';
import '../app_theme.dart';
import 'court_scene.dart';

class VenueCard extends StatelessWidget {
  final Map<String, dynamic> venue;
  final VoidCallback onTap;

  const VenueCard({super.key, required this.venue, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFFFDFBF3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE6E1CC)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _VenueImage(url: venue['imageUrl'] as String?),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(venue['name'] ?? '', style: heading(20)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16, color: AppColors.red),
                      const SizedBox(width: 6),
                      Text(
                        venue['location'] ?? '',
                        style: const TextStyle(color: AppColors.darkGreen, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 16, color: AppColors.red),
                      const SizedBox(width: 6),
                      Text(
                        '${venue['openingTime']} – ${venue['closingTime']}',
                        style: const TextStyle(color: AppColors.darkGreen, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    venue['description'] ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.darkGreen, fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  // Dark green button
                  Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.darkGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'View courts',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Icon(Icons.arrow_forward, size: 18, color: AppColors.yellow),
                      ],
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


class _VenueImage extends StatelessWidget {
  final String? url;
  const _VenueImage({this.url});

  @override
  Widget build(BuildContext context) {
    const fallback = CourtScene(height: 170);
    if (url == null || url!.isEmpty) return fallback;

    return SizedBox(
      height: 170,
      width: double.infinity,
      child: Image.network(
        url!,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const ColoredBox(
            color: AppColors.darkGreen,
            child: Center(child: CircularProgressIndicator(color: AppColors.yellow)),
          );
        },
        errorBuilder: (context, error, stack) => fallback,
      ),
    );
  }
}