import 'package:flutter/material.dart';
import '../services/navigation_mode.dart';

class NavigationModePicker extends StatelessWidget {
  const NavigationModePicker(
      {super.key,
      required this.mode,
      required this.arAvailable,
      required this.onChanged});
  final GuidanceMode mode;
  final bool arAvailable;
  final ValueChanged<GuidanceMode> onChanged;
  @override
  Widget build(BuildContext context) => DropdownButton<GuidanceMode>(
        value: mode,
        dropdownColor: const Color(0xFF44002D),
        underline: const SizedBox(),
        style: const TextStyle(color: Colors.white),
        items: [
          const DropdownMenuItem(
              value: GuidanceMode.map, child: Text('Map view')),
          const DropdownMenuItem(
              value: GuidanceMode.camera, child: Text('Camera view')),
          DropdownMenuItem(
              value: GuidanceMode.ar,
              enabled: arAvailable,
              child: Text(arAvailable ? 'AR view' : 'AR unavailable',
                  style: TextStyle(
                      color: arAvailable ? Colors.white : Colors.white38))),
        ],
        onChanged: (value) {
          if (value != null && (value != GuidanceMode.ar || arAvailable)) {
            onChanged(value);
          }
        },
      );
}
