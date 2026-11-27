import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum GuidanceMode { map, camera, ar }

enum ArAvailability { installed, needsInstall, unsupported, unknown }

class NavigationCapabilities {
  static const channel = MethodChannel('msutcto/campus_ar/availability');

  static Future<ArAvailability> checkAr() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return ArAvailability.unsupported;
    }
    try {
      final value = await channel
          .invokeMethod<String>('check')
          .timeout(const Duration(seconds: 4));
      return ArAvailability.values.firstWhere((status) => status.name == value,
          orElse: () => ArAvailability.unknown);
    } on PlatformException {
      return ArAvailability.unknown;
    } on MissingPluginException {
      return ArAvailability.unsupported;
    } on TimeoutException {
      return ArAvailability.unknown;
    }
  }

  // Installing AR support always requires a separate, explicit AR selection.
  static GuidanceMode preferred(ArAvailability status) =>
      status == ArAvailability.installed
          ? GuidanceMode.ar
          : GuidanceMode.camera;
}
