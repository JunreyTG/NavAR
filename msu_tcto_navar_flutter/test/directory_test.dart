import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msu_tcto_navar_flutter/models/poi_model.dart';
import 'package:msu_tcto_navar_flutter/screens/map_screen.dart';
import 'package:msu_tcto_navar_flutter/services/api_service.dart';
import 'gallery_test.dart' show pois;

class GalleryApi extends ApiService {
  @override
  Future<List<Poi>> getPois(
          {String? search,
          String? category,
          String? zone,
          double? userLat,
          double? userLng}) async =>
      pois;
}

void main() {
  testWidgets('Directory search and zone filters narrow the gallery',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    await tester
        .pumpWidget(MaterialApp(home: MapScreen(apiService: GalleryApi())));
    await tester.pumpAndSettle();
    expect(find.text('2 destinations to discover'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Computer');
    await tester.pumpAndSettle();
    expect(find.text('1 destination to discover'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tester.ensureVisible(find.text('Fisheries'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fisheries'));
    await tester.pumpAndSettle();
    expect(find.text('1 destination to discover'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Computer');
    await tester.pumpAndSettle();
    expect(find.text('No destinations found'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
}
