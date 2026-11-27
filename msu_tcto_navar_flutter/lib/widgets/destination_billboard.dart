import 'package:flutter/material.dart';

/// Screen-space billboard attached to a native projected world position.
class DestinationBillboard extends StatelessWidget {
  const DestinationBillboard(
      {super.key,
      required this.name,
      required this.distanceMeters,
      this.offscreenDirection});
  final String name;
  final double distanceMeters;
  final String? offscreenDirection;
  @override
  Widget build(BuildContext context) => IgnorePointer(
          child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
            color: const Color(0xEE520039),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFF6BD8)),
            boxShadow: const [
              BoxShadow(color: Colors.black45, blurRadius: 12)
            ]),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(name,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                  color: const Color(0xFFCF008D),
                  borderRadius: BorderRadius.circular(20)),
              child: Text('${distanceMeters.round()} m',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w800))),
          if (offscreenDirection != null)
            Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(offscreenDirection!,
                    textAlign: TextAlign.center,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 11))),
        ]),
      ));
}
