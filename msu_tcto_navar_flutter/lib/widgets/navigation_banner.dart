import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/route_model.dart';

class NavigationBanner extends StatelessWidget {
  const NavigationBanner({
    super.key,
    required this.route,
    required this.onCancel,
  });

  final RouteModel route;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final currentInstruction = route.turnInstructions.isNotEmpty
        ? route.turnInstructions.first
        : 'Continue toward your destination';

    return Material(
      elevation: 10,
      borderRadius: BorderRadius.circular(22),
      color: AppTheme.maroon,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: AppTheme.maroon,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.directions_walk_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentInstruction,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${route.totalDistanceMeters.round()} m remaining • '
                        '${route.estimatedWalkTimeMinutes.toStringAsFixed(1)} min walk',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white70,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onCancel,
                icon: const Icon(Icons.close_rounded),
                label: const Text('Cancel Navigation'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
