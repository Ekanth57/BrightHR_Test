// Widget test for the main app
//
// Tests the basic app startup and navigation functionality

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tech_task/main.dart';

void main() {
  testWidgets('App loads and shows Posts page', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Wait for the app to load
    await tester.pumpAndSettle();

    // Verify that the Posts page is displayed
    expect(find.text('Posts'), findsOneWidget);

    // Verify that the navigation bar is present
    expect(find.byType(NavigationBar), findsOneWidget);

    // Verify that we have navigation items
    expect(find.text('Favorites'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
