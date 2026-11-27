import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/poi_model.dart';
import '../models/route_model.dart';

class PoiDetailCard extends StatelessWidget {
  const PoiDetailCard({
    super.key,
    required this.poi,
    required this.isFetchingRoute,
    required this.route,
    required this.onNavigate,
  });

  final Poi poi;
  final bool isFetchingRoute;
  final RouteModel? route;
  final VoidCallback onNavigate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final activeRoute = route?.destinationId == poi.id ? route : null;

    return Material(
      elevation: 10,
      borderRadius: BorderRadius.circular(20),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ZoneBadge(zone: poi.zone),
            const SizedBox(height: 10),
            Text(
              poi.name,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            _DetailRow(
              icon: Icons.business_outlined,
              label: poi.building,
            ),
            const SizedBox(height: 6),
            _DetailRow(
              icon: Icons.layers_outlined,
              label: poi.floor,
            ),
            const SizedBox(height: 6),
            _DetailRow(
              icon: Icons.gps_fixed,
              label:
                  '${poi.position.latitude.toStringAsFixed(6)}, ${poi.position.longitude.toStringAsFixed(6)}',
              monospace: true,
            ),
            const SizedBox(height: 6),
            _DetailRow(
              icon: Icons.straighten,
              label: poi.distanceMeters == null
                  ? 'Distance unavailable'
                  : '${poi.distanceMeters!.round()} m away',
            ),
            if (activeRoute != null) ...[
              const SizedBox(height: 8),
              Text(
                '${activeRoute.totalDistanceMeters.round()} m route • '
                '${activeRoute.estimatedWalkTimeMinutes.toStringAsFixed(1)} min walk',
                style: textTheme.bodySmall?.copyWith(
                  color: AppTheme.maroon,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isFetchingRoute ? null : onNavigate,
                icon: isFetchingRoute
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    : const Icon(Icons.navigation_rounded),
                label: Text(
                    isFetchingRoute ? 'Finding route...' : 'Navigate Here'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.maroon,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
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

class _ZoneBadge extends StatelessWidget {
  const _ZoneBadge({required this.zone});

  final String zone;

  @override
  Widget build(BuildContext context) {
    final isFisheriesZone = zone.toLowerCase().contains('fisheries');
    final color = isFisheriesZone ? const Color(0xFFE53935) : AppTheme.maroon;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        zone,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    this.monospace = false,
  });

  final IconData icon;
  final String label;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.black54),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.black87,
                  fontFamily: monospace ? 'monospace' : null,
                ),
          ),
        ),
      ],
    );
  }
}
