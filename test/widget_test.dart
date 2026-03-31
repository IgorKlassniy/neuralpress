// Basic Flutter widget smoke test for NEURALPRESS app.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:neuralpress/main.dart';
import 'package:neuralpress/src/core/utils/constants.dart';

void main() {
  testWidgets('App smoke test - verifies app builds and displays title',
      (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: MediaOptimizerApp(),
      ),
    );

    // Verify that the app title is displayed in the AppBar.
    expect(find.text(appTitle), findsOneWidget);
  });
}
