import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:msu_tcto_navar_flutter/models/poi_model.dart';
import 'package:msu_tcto_navar_flutter/widgets/floating_destination_card.dart';

void main() {
  const office = Poi(
      id: 'office',
      name: 'Campus Registrar Office',
      building: 'Administration Building',
      category: 'Office',
      floor: 'Ground floor',
      zone: 'Main campus',
      position: LatLng(5, 119));
  testWidgets(
      'Office location, live distance, and details action remain visible on a narrow phone',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var taps = 0;
    Widget view(double meters) => MaterialApp(
        home: Scaffold(
            body: Center(
                child: FloatingDestinationCard(
                    poi: office,
                    distanceMeters: meters,
                    onTap: () => taps++))));
    await tester.pumpWidget(view(81));
    expect(find.text('Campus Registrar Office'), findsOneWidget);
    expect(find.text('Administration Building - Ground floor'), findsOneWidget);
    expect(find.text('~81 m'), findsOneWidget);
    await tester.tap(find.text('Campus Registrar Office'));
    expect(taps, 1);
    await tester.pumpWidget(view(42));
    expect(find.text('~42 m'), findsOneWidget);
    expect(find.text('~81 m'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Arrival and GPS uncertainty are clearly identified',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: FloatingDestinationCard(
                poi: office, distanceMeters: 3, arrived: true, onTap: () {}))));
    expect(find.text('DESTINATION REACHED'), findsOneWidget);
    expect(find.text('Arrived'), findsOneWidget);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: FloatingDestinationCard(
                poi: office,
                distanceMeters: 20,
                uncertain: true,
                onTap: () {}))));
    expect(find.text('GPS uncertain - tap for details'), findsOneWidget);
    expect(find.text('Arrived'), findsNothing);
  });
}
