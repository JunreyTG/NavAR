import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:msu_tcto_navar_flutter/models/route_model.dart';
import 'package:msu_tcto_navar_flutter/widgets/route_following_map.dart';

class _OfflineTiles extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      const AssetImage('assets/msu_map.png');
}

void main() {
  const distance = Distance(roundResult: false);
  const start = LatLng(5, 119);
  final end = distance.offset(start, 100, 0);
  final route = RouteModel(
      destinationId: 'test',
      totalDistanceMeters: 100,
      estimatedWalkTimeMinutes: 2,
      waypoints: [start, end],
      turnInstructions: ['Walk forward']);
  final tiles = _OfflineTiles();
  Position fix(LatLng point, {double accuracy = 5}) => Position(
      latitude: point.latitude,
      longitude: point.longitude,
      timestamp: DateTime.now(),
      accuracy: accuracy,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0);
  Widget view(Position position, {VoidCallback? recalculate}) => MaterialApp(
      home: Scaffold(
          body: RouteFollowingMap(
              route: route,
              position: position,
              destination: end,
              nextWaypoint: 1,
              tileProvider: tiles,
              onRecalculate: recalculate ?? () {})));

  testWidgets(
      'Marker follows path; panning pauses following and button resumes',
      (tester) async {
    await tester.pumpWidget(view(fix(start)));
    await tester.pumpAndSettle();
    expect(find.text('Following campus pathway'), findsOneWidget);
    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    final controller = map.mapController!;
    map.options.onPositionChanged!(controller.camera, true);
    await tester.pump();
    expect(find.byTooltip('Resume following your location'), findsOneWidget);
    final moved = distance.offset(start, 50, 0);
    await tester.pumpWidget(view(fix(distance.offset(moved, 5, 90))));
    await tester.pumpAndSettle();
    final marker =
        tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers.first;
    expect(distance(marker.point, moved), lessThan(.2));
    expect(distance(controller.camera.center, start), lessThan(1));
    await tester.tap(find.byTooltip('Resume following your location'));
    await tester.pumpAndSettle();
    expect(distance(controller.camera.center, moved), lessThan(1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
      'Off-route offers recalculation; poor accuracy shows uncertainty circle',
      (tester) async {
    var requests = 0;
    final gps = distance.offset(start, 40, 270);
    await tester.pumpWidget(view(fix(gps), recalculate: () => requests++));
    await tester.pumpAndSettle();
    expect(find.textContaining('You are off route'), findsOneWidget);
    await tester.tap(find.text('Recalculate route'));
    expect(requests, 1);
    await tester.pumpWidget(view(fix(gps, accuracy: 40)));
    await tester.pumpAndSettle();
    expect(find.textContaining('GPS uncertain'), findsOneWidget);
    expect(find.byType(CircleLayer), findsOneWidget);
    expect(find.text('Recalculate route'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
