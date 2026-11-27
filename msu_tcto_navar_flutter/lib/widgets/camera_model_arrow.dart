import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../services/ar_guidance_math.dart';
import '../services/ar_model.dart';

/// Renders the supplied triangle mesh with perspective, depth sorting and lighting.
/// It is a camera-relative 3D overlay and requires no native AR session.
class CameraModelArrow extends StatefulWidget {
  const CameraModelArrow({super.key, required this.yaw});
  final double yaw;
  @override
  State<CameraModelArrow> createState() => _CameraModelArrowState();
}

class _CameraModelArrowState extends State<CameraModelArrow> {
  late final Future<ArModel> _model =
      ArModel.load('assets/models/camera_arrow_3d.gltf');
  @override
  Widget build(BuildContext context) => Semantics(
        label:
            '3D arrow toward next waypoint: ${cameraDirection(widget.yaw).label}',
        child: SizedBox(
            width: 340,
            height: 370,
            child: Column(children: [
              SizedBox(
                  width: 340,
                  height: 300,
                  child: FutureBuilder<ArModel>(
                      future: _model,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Center(
                              child: Text(
                                  'Arrow unavailable. Follow the mini-map.',
                                  style: TextStyle(color: Colors.white)));
                        }
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        // Fused sensor samples already arrive continuously. Do not restart
                        // a long animation on each sample: that introduces visible turn lag.
                        return CustomPaint(
                            painter:
                                CameraArrowPainter(snapshot.data!, widget.yaw));
                      })),
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                  decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(24)),
                  child: Text(cameraDirection(widget.yaw).label,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold))),
              const Text('NEXT WAYPOINT',
                  style: TextStyle(
                      color: Colors.white70, fontSize: 10, letterSpacing: 1.4)),
            ])),
      );
}

typedef _Point3 = ({double x, double y, double z});
_Point3 _viewPoint(double x, double y, double z, double yaw) {
  // -Z is forward. Positive compass yaw turns the arrow to the viewer's right.
  final angle = -yaw * math.pi / 180;
  final rx = x * math.cos(angle) + z * math.sin(angle);
  final rz = -x * math.sin(angle) + z * math.cos(angle);
  const pitch = math.pi / 3;
  return (
    x: rx,
    y: y * math.cos(pitch) - rz * math.sin(pitch),
    z: y * math.sin(pitch) + rz * math.cos(pitch)
  );
}

Offset _project(_Point3 p, Size size) {
  final scale = math.min(size.width, size.height) * 1.6 / (3.5 - p.z);
  return Offset(size.width / 2 + p.x * scale, size.height / 2 - p.y * scale);
}

/// Also used by orientation tests so compass heading maps to visible direction.
Offset projectCameraArrowPoint(
        double x, double y, double z, double yaw, Size size) =>
    _project(_viewPoint(x, y, z, yaw), size);

class CameraArrowPainter extends CustomPainter {
  const CameraArrowPainter(this.model, this.yaw);
  final ArModel model;
  final double yaw;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final faces = <({Path path, Color color, double depth})>[];
    for (final primitive in model.primitives) {
      final positions = primitive['positions'] as Float32List;
      final normals = primitive['normals'] as Float32List;
      final color = primitive['color'] as List<double>;
      for (var i = 0; i < positions.length; i += 9) {
        final points = [
          for (var j = 0; j < 9; j += 3)
            _viewPoint(positions[i + j], positions[i + j + 1],
                positions[i + j + 2], yaw)
        ];
        final normal =
            _viewPoint(normals[i], normals[i + 1], normals[i + 2], yaw);
        final shade =
            (.4 + .6 * (normal.x * -.35 + normal.y * .7 + normal.z * .6).abs())
                .clamp(0.0, 1.0);
        final screen = points.map((p) => _project(p, size)).toList();
        final path = Path()
          ..moveTo(screen[0].dx, screen[0].dy)
          ..lineTo(screen[1].dx, screen[1].dy)
          ..lineTo(screen[2].dx, screen[2].dy)
          ..close();
        faces.add((
          path: path,
          color: Color.fromRGBO(
              (color[0] * shade * 255).round(),
              (color[1] * shade * 255).round(),
              (color[2] * shade * 255).round(),
              color[3]),
          depth: points.fold<double>(0, (sum, p) => sum + p.z) / 3
        ));
      }
    }
    faces.sort((a, b) => a.depth.compareTo(b.depth));
    for (final face in faces) {
      canvas.drawPath(
          face.path,
          Paint()
            ..color = face.color
            ..style = PaintingStyle.fill);
      // Matching hairline edges prevent anti-alias seams between coplanar triangles.
      canvas.drawPath(
          face.path,
          Paint()
            ..color = face.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = .5);
    }
  }

  @override
  bool shouldRepaint(CameraArrowPainter oldDelegate) =>
      model != oldDelegate.model || yaw != oldDelegate.yaw;
}
