import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msu_tcto_navar_flutter/models/poi_model.dart';
import 'package:msu_tcto_navar_flutter/services/api_service.dart';
import 'package:msu_tcto_navar_flutter/screens/destination_grid_screen.dart';
import 'gallery_test.dart' show pois;
import 'package:msu_tcto_navar_flutter/services/destination_catalog.dart';

class GridApi extends ApiService {
  String? category, search;
  @override
  Future<List<Poi>> getPois(
      {String? category,
      String? search,
      String? zone,
      double? userLat,
      double? userLng}) async {
    this.category = category;
    this.search = search;
    return pois
        .where((p) =>
            search == null ||
            p.name.toLowerCase().contains(search.toLowerCase()))
        .toList();
  }
}

void main() {
  test(
      'All includes each building and every office without losing shared-building offices',
      () {
    final all = destinationEntries(pois, 'All');
    expect(all, hasLength(3));
    expect(all.where((e) => e.isBuilding), hasLength(1));
    expect(
        all.where((e) => !e.isBuilding).map((e) => e.poi.id), ['one', 'two']);
    final buildings = destinationEntries(pois, 'Buildings');
    expect(buildings.single.title, 'Academic Complex');
    expect(buildings.single.offices!.map((p) => p.id), ['one', 'two']);
    expect(destinationEntries(pois, 'Offices'), hasLength(2));
  });
  testWidgets(
      'Buildings lists office-backed buildings and opens all their offices',
      (tester) async {
    final api = GridApi();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester
        .pumpWidget(MaterialApp(home: DestinationGridScreen(apiService: api)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buildings'));
    await tester.pumpAndSettle();
    expect(api.category, 'Buildings');
    expect(find.text('1 destination'), findsOneWidget);
    await tester.tap(find.text('Academic Complex'));
    await tester.pumpAndSettle();
    expect(find.text(pois.first.name), findsOneWidget);
    expect(find.text(pois.last.name), findsOneWidget);
    expect(find.text('3rd Floor'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
  testWidgets(
      'Destination picker searches, filters categories and falls back for photos',
      (tester) async {
    final api = GridApi();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester
        .pumpWidget(MaterialApp(home: DestinationGridScreen(apiService: api)));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(5));
    await tester.tap(find.text('Offices'));
    await tester.pumpAndSettle();
    expect(api.category, 'Offices');
    await tester.enterText(find.byType(TextField), 'no such landmark');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(api.search, 'no such landmark');
    expect(find.text('No matching landmarks'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
}
