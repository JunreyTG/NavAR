import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msu_tcto_navar_flutter/services/ar_guidance_math.dart';
import 'package:msu_tcto_navar_flutter/widgets/camera_direction_arrow.dart';

void main() {
  test('Directions follow the phone rather than cardinal coordinates', () {
    expect(cameraDirection(relativeYaw(90, 90)), CameraDirection.forward);
    expect(cameraDirection(relativeYaw(90, 0)), CameraDirection.right);
    expect(cameraDirection(relativeYaw(90, 180)), CameraDirection.left);
    expect(cameraDirection(relativeYaw(90, 270)), CameraDirection.behind);
    expect(cameraDirection(359), CameraDirection.forward);
    expect(cameraDirection(-90), CameraDirection.left);
  });

  test('Small compass noise does not flicker direction labels', () {
    expect(cameraDirection(39, previous: CameraDirection.forward),
        CameraDirection.forward);
    expect(cameraDirection(41, previous: CameraDirection.forward),
        CameraDirection.right);
    expect(cameraDirection(32, previous: CameraDirection.right),
        CameraDirection.right);
    expect(cameraDirection(29, previous: CameraDirection.right),
        CameraDirection.forward);
    expect(cameraDirection(142, previous: CameraDirection.behind),
        CameraDirection.behind);
    expect(cameraDirection(139, previous: CameraDirection.behind),
        CameraDirection.right);
    expect(cameraDirection(328, previous: CameraDirection.left),
        CameraDirection.left);
  });

  testWidgets('Arrow and label update live and cross north by shortest arc',
      (tester) async {
    Widget view(double yaw, CameraDirection direction) => MaterialApp(
        home: Scaffold(
            body: Center(
                child: CameraDirectionArrow(yaw: yaw, direction: direction))));
    await tester.pumpWidget(view(355, CameraDirection.left));
    expect(find.text('Left'), findsOneWidget);
    await tester.pumpWidget(view(5, CameraDirection.forward));
    expect(find.text('Forward'), findsOneWidget);
    final rotation = tester.widget<TweenAnimationBuilder<double>>(
        find.byKey(const ValueKey('camera-arrow-rotation')));
    expect(rotation.tween.end, closeTo(365, .0001));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpWidget(view(270, CameraDirection.left));
    expect(find.text('Left'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
