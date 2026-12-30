import 'package:calendrier_fruits_et_legumes/main.dart';
import 'package:calendrier_fruits_et_legumes/pages/fruit_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('calendar and list views load seasonal data', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'showHomeDialog': false,
      'showFruits': true,
      'showLegumes': true,
      'showCereales': true,
      'sortBy': 'pertinence',
    });

    await tester.pumpWidget(const MainApp());
    await tester.pumpAndSettle();

    expect(find.text('Calendrier Fruits et Légumes'), findsOneWidget);
    expect(find.text('Calendrier'), findsOneWidget);
    expect(find.text('Liste'), findsOneWidget);

    // Switch to the list view and search for an item.
    await tester.tap(find.text('Liste'));
    await tester.pumpAndSettle();

    final searchField = find.byType(TextField);
    expect(searchField, findsOneWidget);
    await tester.enterText(searchField, 'fraise');
    await tester.pumpAndSettle();

    expect(find.text('Fraise'), findsOneWidget);

    // Opening a search result shows the detail page.
    await tester.tap(find.text('Fraise'));
    await tester.pumpAndSettle();
    expect(find.byType(FruitDetailPage), findsOneWidget);
  });
}
