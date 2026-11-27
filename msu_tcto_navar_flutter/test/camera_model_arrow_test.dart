import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msu_tcto_navar_flutter/services/ar_model.dart';
import 'package:msu_tcto_navar_flutter/widgets/camera_model_arrow.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
      'Supplied apelab arrow retains its 24 triangles, solid thickness and purple material',
      () async {
    final model = await ArModel.load('assets/models/camera_arrow_3d.gltf');
    expect(model.primitives, hasLength(1));
    final part = model.primitives.single;
    expect((part['positions'] as Float32List).length, 24 * 9);
    expect(part['color'], [.13, .04, .49, 1.0]);
    final p = part['positions'] as Float32List;
    final ys = [for (var i = 1; i < p.length; i += 3) p[i]];
    expect(
        ys.reduce((a, b) => a > b ? a : b) - ys.reduce((a, b) => a < b ? a : b),
        greaterThan(.1));
  });
  test('Mesh forward axis follows compass yaw in screen space', () {
    const size = Size(340, 300);
    expect(projectCameraArrowPoint(0, 0, -.8, 0, size).dy, lessThan(150));
    expect(projectCameraArrowPoint(0, 0, -.8, 90, size).dx, greaterThan(170));
    expect(projectCameraArrowPoint(0, 0, -.8, 180, size).dy, greaterThan(150));
    expect(projectCameraArrowPoint(0, 0, -.8, 270, size).dx, lessThan(170));
    final before = projectCameraArrowPoint(0, 0, -.8, 359, size);
    final after = projectCameraArrowPoint(0, 0, -.8, 1, size);
    expect((before - after).distance, lessThan(5));
  });
  testWidgets('Actual mesh renders for forward, right and behind headings',
      (tester) async {
    final model = await tester
        .runAsync(() => ArModel.load('assets/models/camera_arrow_3d.gltf'));
    await tester.binding.setSurfaceSize(const Size(1020, 300));
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            backgroundColor: const Color(0xFF202530),
            body: Row(children: [
              for (final yaw in [0.0, 90.0, 180.0])
                SizedBox(
                    width: 340,
                    height: 300,
                    child:
                        CustomPaint(painter: CameraArrowPainter(model!, yaw)))
            ]))));
    await expectLater(find.byType(Scaffold),
        matchesGoldenFile('previews/camera-apelab-arrow.png'));
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
}
