// File path: test/widget_test.dart
//
// Smoke test sebenar untuk My Spending (bukan counter test default).
//  - pump MyApp, pastikan skrin utama ("My Groups.") dipaparkan
//  - buka modal Create Group guna FAB (+), pastikan "Create New Group" muncul

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:my_spending/main.dart';

void main() {
  testWidgets('Home screen renders and create-group modal opens',
      (WidgetTester tester) async {
    // SharedPreferences perlu di-mock dalam test (tiada platform store sebenar).
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Header utama mesti ada selepas settings dimuat.
    expect(find.text('My Groups.'), findsOneWidget);

    // Buka modal cipta group guna FAB (+).
    final fab = find.widgetWithIcon(FloatingActionButton, Icons.add);
    expect(fab, findsOneWidget);
    await tester.tap(fab);
    await tester.pumpAndSettle();

    expect(find.text('Create New Group'), findsOneWidget);
  });
}
