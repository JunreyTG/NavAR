import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:msu_tcto_navar_flutter/models/poi_model.dart';
import 'package:msu_tcto_navar_flutter/widgets/campus_gallery.dart';
import 'package:msu_tcto_navar_flutter/screens/welcome_screen.dart';

const pois = [
  Poi(
      id: 'one',
      name:
          'College of Oceanography, Fisheries, Environmental Science, and Technology (COFEST)',
      building: 'Academic Complex',
      category: 'Academic Offices',
      floor: 'Ground Floor',
      zone: 'Fisheries Zone',
      position: LatLng(5, 119),
      description:
          'Explore fisheries, oceanography and environmental science college offices.',
      imageUrl: 'assets/gallery/cofest.jpg',
      imageCaption: 'COFEST Fisheries campus building'),
  Poi(
      id: 'two',
      name: 'College of Computer Studies',
      building: 'Academic Complex',
      category: 'Academic Offices',
      floor: '3rd Floor',
      zone: 'Main Campus Zone',
      position: LatLng(5, 119),
      description: 'Find the computer studies college offices.',
      imageUrl: 'assets/gallery/ccs.jpg'),
];
void main() {
  testWidgets(
      'Gallery fits narrow and wide screens; building opens its offices',
      (tester) async {
    for (final width in [360.0, 1100.0]) {
      await tester.binding.setSurfaceSize(Size(width, 850));
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: CampusGallery(
                  pois: pois, buildings: false, onSelect: (_) {}))));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body:
                CampusGallery(pois: pois, buildings: true, onSelect: (_) {}))));
    await tester.pumpAndSettle();
    expect(find.text('Academic Complex'), findsOneWidget);
    await tester.tap(find.text('View offices →'));
    await tester.pumpAndSettle();
    expect(find.text('2 offices in this building'), findsOneWidget);
    expect(find.text('College of Computer Studies'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });
  testWidgets('Guest welcome opens getting started', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue as campus guest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as campus guest'));
    await tester.pumpAndSettle();
    expect(find.text('Explore campus'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
}
