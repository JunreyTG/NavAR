import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msu_tcto_navar_flutter/services/navigation_mode.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);
  tearDown(() {
    messenger.setMockMethodCallHandler(NavigationCapabilities.channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  for (final status in ArAvailability.values) {
    test('Native availability ${status.name} chooses the correct default',
        () async {
      final calls = <String>[];
      messenger.setMockMethodCallHandler(NavigationCapabilities.channel,
          (call) async {
        calls.add(call.method);
        return status.name;
      });
      final result = await NavigationCapabilities.checkAr();
      expect(result, status);
      expect(
          NavigationCapabilities.preferred(result),
          status == ArAvailability.installed
              ? GuidanceMode.ar
              : GuidanceMode.camera);
      // Capability inspection never asks native code to install AR.
      expect(calls, ['check']);
    });
  }

  test('Missing native plugin safely selects camera', () async {
    expect(await NavigationCapabilities.checkAr(), ArAvailability.unsupported);
  });
  test('Native error remains unknown rather than claiming device support',
      () async {
    messenger.setMockMethodCallHandler(NavigationCapabilities.channel,
        (_) async {
      throw PlatformException(code: 'unavailable');
    });
    expect(await NavigationCapabilities.checkAr(), ArAvailability.unknown);
  });
  test('Unexpected native result falls back without installing', () async {
    messenger.setMockMethodCallHandler(
        NavigationCapabilities.channel, (_) async => 'other');
    expect(await NavigationCapabilities.checkAr(), ArAvailability.unknown);
  });
  test('Desktop never invokes the AR plugin', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    messenger.setMockMethodCallHandler(NavigationCapabilities.channel,
        (_) async => fail('Native AR called on desktop'));
    expect(await NavigationCapabilities.checkAr(), ArAvailability.unsupported);
  });
}
