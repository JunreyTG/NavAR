import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msu_tcto_navar_flutter/services/navigation_mode.dart';
import 'package:msu_tcto_navar_flutter/widgets/navigation_view_panel.dart';

void main() {
  testWidgets(
      'Compact mode dropdown switches camera/map and disables unsupported AR',
      (tester) async {
    var mode = GuidanceMode.map;
    var expanded = false;
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: StatefulBuilder(
                builder: (context, setState) => Align(
                    alignment: Alignment.topCenter,
                    child: NavigationViewPanel(
                        title: 'A long campus office destination name',
                        mode: mode,
                        arAvailability: ArAvailability.unsupported,
                        expanded: expanded,
                        maxDetailsHeight: 120,
                        onToggleDetails: () =>
                            setState(() => expanded = !expanded),
                        onSelectMode: (value) => setState(() => mode = value),
                        onEndRoute: () {},
                        details: const Text('Route metrics')))))));
    expect(find.text('Route metrics'), findsNothing);
    await tester.tap(find.byTooltip('Show route details'));
    await tester.pumpAndSettle();
    expect(find.text('Route metrics'), findsOneWidget);
    await tester.tap(find.byTooltip('Hide route details'));
    await tester.pumpAndSettle();
    expect(find.text('Route metrics'), findsNothing);
    await tester.tap(find.byTooltip('Switch navigation mode'));
    await tester.pumpAndSettle();
    final ar = tester.widget<PopupMenuItem<GuidanceMode>>(
        find.widgetWithText(PopupMenuItem<GuidanceMode>, 'AR unavailable'));
    expect(ar.enabled, isFalse);
    await tester.tap(find.text('Camera guidance'));
    await tester.pumpAndSettle();
    expect(mode, GuidanceMode.camera);
    await tester.tap(find.byTooltip('Switch navigation mode'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Map view'));
    await tester.pumpAndSettle();
    expect(mode, GuidanceMode.map);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Expanded details scroll without overflow on short screens',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(568, 320));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Align(
                alignment: Alignment.topCenter,
                child: NavigationViewPanel(
                    title: 'Office',
                    mode: GuidanceMode.camera,
                    arAvailability: ArAvailability.needsInstall,
                    expanded: true,
                    maxDetailsHeight: 90,
                    onToggleDetails: () {},
                    onSelectMode: (_) {},
                    onEndRoute: () {},
                    details: Column(
                        children:
                            List.generate(12, (i) => Text('Detail $i'))))))));
    await tester.pumpAndSettle();
    expect(
        tester.getSize(find.byType(NavigationViewPanel)).height, lessThan(170));
    expect(tester.takeException(), isNull);
  });
}
