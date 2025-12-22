// Basic Flutter widget test for PixelForge app.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:toolbox/main.dart';

void main() {
  testWidgets('PixelForge app launches', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PixelForgeApp());

    // Verify that the app loads (intro page shows)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
