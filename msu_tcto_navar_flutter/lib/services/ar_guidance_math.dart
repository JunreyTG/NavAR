import 'dart:math' as math;
import 'package:latlong2/latlong.dart';

double relativeYaw(double target, double device) =>
    (target - device + 360) % 360;

/// SLERP on the unit yaw circle, taking the shortest arc across north.
double slerpYaw(double current, double target, double amount) {
  final delta = (target - current + 540) % 360 - 180;
  return (current + delta * amount.clamp(0, 1) + 360) % 360;
}

class GroundArrow {
  const GroundArrow(this.position, this.bearing);
  final LatLng position;
  final double bearing;
  Map<String, double> toJson() =>
      {'lat': position.latitude, 'lng': position.longitude, 'bearing': bearing};
}

/// One outgoing arrow at each remaining intermediate route node.
/// The final coordinate is reserved for the location pin.
List<GroundArrow> waypointArrows(List<LatLng> remaining) {
  const distance = Distance(roundResult: false);
  return [
    for (var i = 0; i < remaining.length - 1; i++)
      if (distance(remaining[i], remaining[i + 1]) > .01)
        GroundArrow(remaining[i],
            (distance.bearing(remaining[i], remaining[i + 1]) + 360) % 360),
  ];
}

/// Sample ONLY the immediate walkway segment; never shortcut to the POI.
List<GroundArrow> sampleImmediateSegment(LatLng user, LatLng next,
    {double spacing = 1.8, double horizon = 25}) {
  const distance = Distance();
  final length = distance(user, next);
  if (length < .5) return const [];
  final bearing = distance.bearing(user, next);
  final result = <GroundArrow>[];
  for (double offset = math.min(1.5, length / 2);
      offset < math.min(length, horizon);
      offset += spacing) {
    result.add(GroundArrow(
        distance.offset(user, offset, bearing), (bearing + 360) % 360));
  }
  return result;
}

enum CameraDirection {
  forward('Forward'),
  right('Right'),
  behind('Behind you'),
  left('Left');

  const CameraDirection(this.label);
  final String label;
}

/// Relative to the camera, with a small dead band to prevent label flicker.
CameraDirection cameraDirection(double yaw, {CameraDirection? previous}) {
  final signed = (yaw + 540) % 360 - 180;
  final angle = signed.abs();
  if (previous == CameraDirection.forward && angle < 40) return previous!;
  if (previous == CameraDirection.behind && angle > 140) return previous!;
  if (previous == CameraDirection.right && signed >= 30 && signed <= 150) {
    return previous!;
  }
  if (previous == CameraDirection.left && signed <= -30 && signed >= -150) {
    return previous!;
  }
  if (angle <= 35) return CameraDirection.forward;
  if (angle >= 145) return CameraDirection.behind;
  return signed > 0 ? CameraDirection.right : CameraDirection.left;
}
