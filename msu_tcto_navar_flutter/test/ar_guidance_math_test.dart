import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:msu_tcto_navar_flutter/services/ar_guidance_math.dart';

void main() {
  test('Relative yaw and yaw SLERP cross north by the shortest arc', () {
    expect(relativeYaw(5, 355), 10);
    expect(relativeYaw(355, 5), 350);
    expect(slerpYaw(350, 10, .5), closeTo(0, .001));
    expect(slerpYaw(10, 350, .5), closeTo(0, .001));
  });
  test('Ground arrows stop at the next node instead of cutting a corner', () {
    const start = LatLng(5, 119);
    const corner = LatLng(5.0001, 119);
    final arrows = sampleImmediateSegment(start, corner);
    expect(arrows, isNotEmpty);
    expect(arrows.every((a) => a.position.longitude == 119), isTrue);
    expect(arrows.every((a) => a.position.latitude < corner.latitude), isTrue);
    expect(arrows.every((a) => a.bearing == 0), isTrue);
    final longSegment = sampleImmediateSegment(start, const LatLng(5.01, 119));
    expect(const Distance(roundResult: false)(start, longSegment.last.position),
        lessThan(25));
  });
}
