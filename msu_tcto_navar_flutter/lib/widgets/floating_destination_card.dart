import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/poi_model.dart';

/// A screen-space destination card; tapping opens office details.
class FloatingDestinationCard extends StatelessWidget {
  const FloatingDestinationCard(
      {super.key,
      required this.poi,
      required this.distanceMeters,
      required this.onTap,
      this.uncertain = false,
      this.arrived = false});
  final Poi poi;
  final double distanceMeters;
  final VoidCallback onTap;
  final bool uncertain, arrived;

  @override
  Widget build(BuildContext context) => Semantics(
      button: true,
      label: 'Destination details for ${poi.name}',
      child: Material(
          color: const Color(0xEE121820),
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
              onTap: onTap,
              child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    Icon(arrived ? Icons.check_circle : Icons.apartment,
                        color: arrived ? Colors.greenAccent : AppColors.cyan,
                        size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                          Text(arrived ? 'DESTINATION REACHED' : 'DESTINATION',
                              style: const TextStyle(
                                  color: AppColors.cyan,
                                  fontSize: 9,
                                  letterSpacing: 1.2)),
                          const SizedBox(height: 3),
                          Text(poi.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14)),
                          const SizedBox(height: 3),
                          Text('${poi.building} - ${poi.floor}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 11)),
                          Text(
                              uncertain
                                  ? 'GPS uncertain - tap for details'
                                  : 'Approx. straight-line distance - tap for details',
                              maxLines: 2,
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 9)),
                        ])),
                    const SizedBox(width: 8),
                    Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(arrived ? 'Arrived' : '~${distanceMeters.round()} m',
                          style: TextStyle(
                              color: uncertain ? Colors.amber : AppColors.cyan,
                              fontSize: 16,
                              fontWeight: FontWeight.w800)),
                      const Icon(Icons.expand_more,
                          color: Colors.white70, size: 18),
                    ]),
                  ])))));
}
