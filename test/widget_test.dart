// Basic smoke test for FarmLink app entrypoint.
//
// Verifies that the app boots and renders the splash screen without crashing.
// Full DB / navigation flows are tested in integration_test/ (not included here).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:farmlink/main.dart';

void main() {
  testWidgets('App boots and shows splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const FarmLinkApp());

    // Allow a few frames for the providers to settle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('FarmLink Naija'), findsOneWidget);
    expect(find.text('Linking Farmers. Connecting Markets.'), findsOneWidget);
  });
}
