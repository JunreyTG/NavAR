import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A perspective approximation; only native AR anchors chevrons to the ground.
class CameraRouteTrail extends StatelessWidget {
  const CameraRouteTrail({super.key, this.yaw = 0, this.phase = 0});
  final double yaw, phase;
  @override
  Widget build(BuildContext context) => IgnorePointer(
      child: Semantics(
          label: 'Cyan pathway chevrons',
          child: CustomPaint(
              painter: _TrailPainter(yaw, phase),
              child: const SizedBox.expand())));
}

class _TrailPainter extends CustomPainter {
  const _TrailPainter(this.yaw, this.phase);
  final double yaw, phase;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final signed = (yaw + 540) % 360 - 180;
    final bend = (signed / 90).clamp(-1.0, 1.0);
    for (var i = 0; i < 8; i++) {
      final depth = i / 7;
      final perspective = math.pow(depth, 1.7).toDouble();
      final width = size.width * (.10 + .78 * perspective);
      final height = size.height * (.014 + .105 * perspective);
      final center = Offset(size.width * (.5 + bend * .28 * (1 - perspective)),
          size.height * (.08 + .80 * perspective));
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(signed * math.pi / 180);
      final path = Path()
        ..moveTo(-width / 2, 0)
        ..lineTo(0, -height * .48)
        ..lineTo(width / 2, 0)
        ..lineTo(width / 2, height * .50)
        ..lineTo(0, height * .02)
        ..lineTo(-width / 2, height * .50)
        ..close();
      final pulse = .5 + .5 * math.sin(phase * math.pi * 2 + depth * 5);
      canvas.drawPath(
          path,
          Paint()
            ..color =
                const Color(0xFF66FFFF).withValues(alpha: .65 + .28 * pulse));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_TrailPainter oldDelegate) =>
      oldDelegate.yaw != yaw || oldDelegate.phase != phase;
}
