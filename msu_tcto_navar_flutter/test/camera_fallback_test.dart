import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msu_tcto_navar_flutter/services/navigation_mode.dart';
import 'package:msu_tcto_navar_flutter/widgets/navigation_mode_picker.dart';
import 'package:msu_tcto_navar_flutter/widgets/camera_guidance_view.dart';
import 'package:msu_tcto_navar_flutter/widgets/camera_model_arrow.dart';

void main() {
  testWidgets(
      'Unsupported phones can choose Camera and Map while AR stays disabled',
      (tester) async {
    var selected = GuidanceMode.camera;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: NavigationModePicker(
                mode: selected,
                arAvailable: false,
                onChanged: (mode) => selected = mode))));
    await tester.tap(find.text('Camera view'));
    await tester.pumpAndSettle();
    final arItem = tester.widget<DropdownMenuItem<GuidanceMode>>(find
        .widgetWithText(DropdownMenuItem<GuidanceMode>, 'AR unavailable')
        .last);
    expect(arItem.enabled, isFalse);
    await tester.tap(find.text('Map view').last);
    await tester.pumpAndSettle();
    expect(selected, GuidanceMode.map);
    expect(NavigationCapabilities.preferred(ArAvailability.unsupported),
        GuidanceMode.camera);
  });
  testWidgets(
      'Camera overlay follows heading and hides directions when sensors are unreliable',
      (tester) async {
    Future<void> show(
        {double yaw = 90, String? warning, bool arrived = false}) async {
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: CameraGuidanceOverlay(
                  yaw: yaw, warning: warning, arrived: arrived))));
      await tester.pump();
    }

    await show();
    expect(find.byType(CameraModelArrow), findsOneWidget);
    expect(find.text('Right'), findsOneWidget);
    await show(warning: 'Compass unavailable');
    expect(find.byType(CameraModelArrow), findsNothing);
    expect(find.text('Compass unavailable'), findsOneWidget);
    await show(arrived: true);
    expect(find.text('YOU HAVE ARRIVED'), findsOneWidget);
    expect(find.byType(CameraModelArrow), findsNothing);
  });
  testWidgets('Camera initialization failure offers a working Map fallback',
      (tester) async {
    const camera = MethodChannel('plugins.flutter.io/camera');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        camera, (call) async => call.method == 'availableCameras' ? [] : null);
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(camera, null));
    var choseMap = false;
    final statuses = <String>[];
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: CameraGuidanceView(
                yaw: 0,
                warning: null,
                arrived: false,
                onStatus: statuses.add,
                onMap: () => choseMap = true))));
    await tester.pumpAndSettle();
    expect(find.text('Use Map view'), findsOneWidget);
    expect(statuses.last, contains('Camera unavailable'));
    await tester.tap(find.text('Use Map view'));
    expect(choseMap, isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
