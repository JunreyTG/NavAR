import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msu_tcto_navar_flutter/services/camera_heading.dart';
import 'package:msu_tcto_navar_flutter/services/ar_guidance_math.dart';
import 'package:msu_tcto_navar_flutter/services/ar_model.dart';
import 'package:msu_tcto_navar_flutter/widgets/camera_guidance_view.dart';
import 'package:msu_tcto_navar_flutter/widgets/camera_model_arrow.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Rear camera heading wins over display heading and normalizes north',
      () {
    expect(cameraHeadingFromEvent(CompassEvent.fromList([270, 90, 15])), 90);
    expect(cameraHeadingFromEvent(CompassEvent.fromList([0, -1, 15])), 359);
    expect(cameraHeadingFromEvent(CompassEvent.fromList([0, 361, 30])), 1);
  });
  test('Invalid tilt and unreliable samples hide directional guidance', () {
    for (final data in [
      [0.0, double.nan, 15.0],
      [0.0, 0.0, 45.0],
      [0.0, 0.0, -1.0]
    ]) {
      expect(cameraHeadingFromEvent(CompassEvent.fromList(data)), isNull);
    }
  });
  testWidgets(
      'Stationary waypoint: each phone turn repaints the mesh on the next frame',
      (tester) async {
    await tester
        .runAsync(() => ArModel.load('assets/models/camera_arrow_3d.gltf'));
    final yaw = ValueNotifier<double>(90);
    addTearDown(yaw.dispose);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: ValueListenableBuilder<double>(
                valueListenable: yaw,
                builder: (context, value, child) => CameraGuidanceOverlay(
                    yaw: value, warning: null, arrived: false)))));
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    CameraArrowPainter painter() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((w) => w.painter)
        .whereType<CameraArrowPainter>()
        .single;
    // The target remains east and GPS never changes; only sensor heading changes.
    for (final heading in [0.0, 45.0, 90.0, 180.0, 359.0, 1.0]) {
      final reading =
          cameraHeadingFromEvent(CompassEvent.fromList([270, heading, 15]));
      yaw.value = relativeYaw(90, reading!);
      await tester.pump();
      expect(painter().yaw, relativeYaw(90, heading));
    }
  });
}
