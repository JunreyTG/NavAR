import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:msu_tcto_navar_flutter/services/ar_model.dart';
import 'package:msu_tcto_navar_flutter/services/ar_guidance_math.dart';
import 'package:msu_tcto_navar_flutter/services/navigation_progress.dart';
import 'package:msu_tcto_navar_flutter/models/route_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
      'Supplied arrow and pin decode with theme materials and meter-scale geometry',
      () async {
    for (final name in ['arrow_3d', 'location_pin_3d']) {
      final model = await ArModel.load('assets/models/$name.gltf');
      expect(model.primitives, hasLength(2));
      expect(model.primitives[0]['color'], [114 / 255, 0.0, 68 / 255, 1.0]);
      expect(model.primitives[1]['color'], [1.0, 179 / 255, 0.0, 1.0]);
      final points = model.primitives
          .expand((p) => (p['positions'] as Float32List).toList())
          .toList();
      final ys = [for (var i = 1; i < points.length; i += 3) points[i]];
      expect(ys.reduce((a, b) => a < b ? a : b), closeTo(0, .00001));
      expect(ys.reduce((a, b) => a > b ? a : b),
          closeTo(name == 'arrow_3d' ? 1.4 / 9 : 1.2, .00001));
      for (final p in model.primitives) {
        expect((p['positions'] as Float32List).length,
            (p['normals'] as Float32List).length);
      }
    }
  });
  test('Invalid model layout is rejected before sending native geometry',
      () async {
    final source =
        jsonDecode(await rootBundle.loadString('assets/models/arrow_3d.gltf'))
            as Map<String, dynamic>;
    (source['accessors'] as List).first['componentType'] = 5123;
    expect(() => ArModel.decode(jsonEncode(source)), throwsFormatException);
  });
  test(
      'Outgoing waypoint arrows retain route corners, despawn and replace on reroute',
      () {
    const points = [
      LatLng(5, 119),
      LatLng(5.001, 119),
      LatLng(5.001, 119.001),
      LatLng(5.002, 119.001)
    ];
    final progress = NavigationProgress(const RouteModel(
        destinationId: 'dest',
        totalDistanceMeters: 333,
        estimatedWalkTimeMinutes: 4,
        waypoints: points,
        turnInstructions: []));
    var arrows = waypointArrows(points.skip(progress.nextWaypoint).toList());
    expect(arrows.map((a) => a.position), [points[1], points[2]]);
    expect(arrows.first.bearing, closeTo(90, .01));
    expect(arrows.last.bearing, closeTo(0, .01));
    progress.update(points[1], 3);
    arrows = waypointArrows(points.skip(progress.nextWaypoint).toList());
    expect(arrows, hasLength(1));
    expect(arrows.first.position, points[2]);
    final replacement = waypointArrows([points[0], points[3]]);
    expect(replacement.single.position, points[0]);
    expect(waypointArrows([points.last]), isEmpty);
    expect(waypointArrows([points.last, points.last]), isEmpty);
  });
}
