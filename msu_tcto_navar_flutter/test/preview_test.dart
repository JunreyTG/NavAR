import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msu_tcto_navar_flutter/core/theme/app_theme.dart';
import 'package:msu_tcto_navar_flutter/screens/map_screen.dart';
import 'package:msu_tcto_navar_flutter/screens/welcome_screen.dart';
import 'package:msu_tcto_navar_flutter/screens/landing_screen.dart';
import 'package:msu_tcto_navar_flutter/widgets/camera_route_trail.dart';
import 'directory_test.dart' show GalleryApi;

void main() {
  testWidgets('Capture redesigned welcome and gallery for visual review',
      (tester) async {
    final file = File('C:/Windows/Fonts/segoeui.ttf');
    if (file.existsSync()) {
      final loader = FontLoader('Segoe UI')
        ..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
      await loader.load();
    }
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const LandingScreen()));
    await tester.runAsync(() => precacheImage(
        const AssetImage('assets/gallery/landing-campus.png'),
        tester.element(find.byType(Scaffold))));
    await tester.runAsync(() => precacheImage(
        const AssetImage('assets/brand/navar-logo.png'),
        tester.element(find.byType(Scaffold))));
    await tester.pumpAndSettle();
    await expectLater(
        find.byType(Scaffold), matchesGoldenFile('previews/landing.png'));
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Choose your destination'), findsOneWidget);
    await tester.pumpWidget(MaterialApp(
        key: const ValueKey('welcome'),
        theme: AppTheme.light,
        home: const WelcomeScreen()));
    await tester.runAsync(() => precacheImage(
        const AssetImage('assets/gallery/campus.jpg'),
        tester.element(find.byType(Scaffold))));
    await tester.pumpAndSettle();
    await expectLater(
        find.byType(Scaffold), matchesGoldenFile('previews/welcome.png'));
    await tester.pumpWidget(MaterialApp(
        key: const ValueKey('gallery'),
        theme: AppTheme.light,
        home: MapScreen(apiService: GalleryApi())));
    await tester.runAsync(() async {
      for (final asset in ['cofest.jpg', 'ccs.jpg']) {
        await precacheImage(AssetImage('assets/gallery/$asset'),
            tester.element(find.byType(Scaffold)));
      }
    });
    await tester.pumpAndSettle();
    await expectLater(
        find.byType(Scaffold), matchesGoldenFile('previews/gallery-phone.png'));
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    await tester.pumpAndSettle();
    await expectLater(find.byType(Scaffold),
        matchesGoldenFile('previews/gallery-desktop.png'));
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(const Size(390, 600));
    await tester.pumpWidget(const MaterialApp(
        key: ValueKey('trail'),
        home: Scaffold(
            backgroundColor: Color(0xFF0D1418), body: CameraRouteTrail())));
    await tester.pumpAndSettle();
    await expectLater(
        find.byType(Scaffold), matchesGoldenFile('previews/cyan-trail.png'));
    await tester.binding.setSurfaceSize(null);
  }, skip: !Platform.isWindows);
}
