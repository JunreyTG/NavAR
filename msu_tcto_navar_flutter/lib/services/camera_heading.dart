import 'package:flutter_compass/flutter_compass.dart';

/// Use the rear camera, not the top/display edge. Invalid tilt or unreliable
/// magnetic readings must not freeze the arrow at an apparently valid bearing.
double? cameraHeadingFromEvent(CompassEvent event) {
  final heading = event.headingForCameraMode;
  if (heading == null ||
      !heading.isFinite ||
      event.accuracy == null ||
      !event.accuracy!.isFinite ||
      event.accuracy! < 0 ||
      event.accuracy! > 30) {
    return null;
  }
  return (heading + 360) % 360;
}
