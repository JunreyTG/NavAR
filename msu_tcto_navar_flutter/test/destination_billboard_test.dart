import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msu_tcto_navar_flutter/widgets/destination_billboard.dart';

void main() {
  testWidgets('Destination label stays readable and updates its distance badge',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: Center(
                child: SizedBox(
                    width: 240,
                    child: DestinationBillboard(
                        name: 'College of Arts and Sciences (CASS)',
                        distanceMeters: 68))))));
    expect(find.text('68 m'), findsOneWidget);
    expect(find.text('College of Arts and Sciences (CASS)'), findsOneWidget);
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: Center(
                child: SizedBox(
                    width: 240,
                    child: DestinationBillboard(
                        name: 'College of Arts and Sciences (CASS)',
                        distanceMeters: 41,
                        offscreenDirection:
                            'Turn left to view destination'))))));
    expect(find.text('41 m'), findsOneWidget);
    expect(find.text('Turn left to view destination'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
