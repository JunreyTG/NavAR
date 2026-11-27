import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/navigation_mode.dart';

class NavigationViewPanel extends StatelessWidget {
  const NavigationViewPanel(
      {super.key,
      required this.title,
      required this.mode,
      required this.arAvailability,
      required this.expanded,
      required this.onToggleDetails,
      required this.onSelectMode,
      required this.onEndRoute,
      required this.details,
      required this.maxDetailsHeight,
      this.switching = false});
  final String title;
  final GuidanceMode mode;
  final ArAvailability arAvailability;
  final bool expanded, switching;
  final VoidCallback onToggleDetails, onEndRoute;
  final ValueChanged<GuidanceMode> onSelectMode;
  final Widget details;
  final double maxDetailsHeight;

  @override
  Widget build(BuildContext context) {
    final arReady = arAvailability == ArAvailability.installed ||
        arAvailability == ArAvailability.needsInstall;
    return Material(
        color: const Color(0xEE121820),
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Expanded(
                child: InkWell(
                    onTap: onToggleDetails,
                    child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                        child: Row(children: [
                          const Icon(Icons.location_on_outlined,
                              color: AppColors.cyan, size: 20),
                          const SizedBox(width: 6),
                          Expanded(
                              child: Text(title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700))),
                        ])))),
            IconButton(
                tooltip: expanded ? 'Hide route details' : 'Show route details',
                onPressed: onToggleDetails,
                visualDensity: VisualDensity.compact,
                icon: Icon(expanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.white70)),
            PopupMenuButton<GuidanceMode>(
                tooltip: 'Switch navigation mode',
                initialValue: mode,
                onSelected: onSelectMode,
                itemBuilder: (_) => [
                      const PopupMenuItem(
                          value: GuidanceMode.map, child: Text('Map view')),
                      PopupMenuItem(
                          value: GuidanceMode.camera,
                          enabled: !switching,
                          child: const Text('Camera guidance')),
                      PopupMenuItem(
                          value: GuidanceMode.ar,
                          enabled: arReady && !switching,
                          child: Text(!arReady
                              ? 'AR unavailable'
                              : arAvailability == ArAvailability.needsInstall
                                  ? 'Set up AR'
                                  : 'AR guidance')),
                    ],
                child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(
                          switching
                              ? 'Opening'
                              : switch (mode) {
                                  GuidanceMode.map => 'Map',
                                  GuidanceMode.camera => 'Camera',
                                  GuidanceMode.ar => 'AR'
                                },
                          style: const TextStyle(
                              color: AppColors.cyan,
                              fontWeight: FontWeight.w700)),
                      const Icon(Icons.arrow_drop_down, color: AppColors.cyan),
                    ]))),
            IconButton(
                tooltip: 'End route',
                onPressed: onEndRoute,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close, color: Colors.white70, size: 20)),
          ]),
          if (expanded)
            ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxDetailsHeight),
                child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: details)),
        ]));
  }
}
