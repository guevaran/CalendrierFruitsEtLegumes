import 'dart:convert';

import 'package:calendrier_fruits_et_legumes/main.dart';
import 'package:calendrier_fruits_et_legumes/pages/fruit_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    'showHomeDialog': false,
    'showFruits': true,
    'showLegumes': true,
    'showCereales': true,
    'sortBy': 'pertinence',
  });

  rootBundle.clear();
  await tester.pumpWidget(const MainApp());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('calendar and list views load seasonal data', (WidgetTester tester) async {
    await pumpApp(tester);

    expect(find.text('Calendrier Fruits et Légumes'), findsOneWidget);
    expect(find.text('Calendrier'), findsOneWidget);
    expect(find.text('Liste'), findsOneWidget);
    expect(find.byTooltip('Mois précédents'), findsOneWidget);
    expect(find.byTooltip('Mois suivants'), findsOneWidget);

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
    expect(find.byTooltip('Mois précédents'), findsOneWidget);
    expect(find.byTooltip('Mois suivants'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
  });

  testWidgets('search text stays applied after filter and sort changes', (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Liste'));
    await tester.pumpAndSettle();
    expect(find.text('Faites défiler les mois'), findsNothing);
    expect(find.byTooltip('Mois précédents'), findsWidgets);
    expect(find.byTooltip('Mois suivants'), findsWidgets);

    // Tapping a month arrow must not open the detail page, including disabled arrows.
    await tester.tap(find.byTooltip('Mois précédents').first);
    await tester.pumpAndSettle();
    expect(find.byType(FruitDetailPage), findsNothing);
    await tester.tap(find.byTooltip('Mois suivants').first);
    await tester.pumpAndSettle();
    expect(find.byType(FruitDetailPage), findsNothing);

    await tester.enterText(find.byType(TextField), 'ch');
    await tester.pumpAndSettle();
    expect(find.text('Fraise'), findsNothing);

    // Changing a filter must not bring back items that do not match the query.
    await tester.tap(find.text('Fruits'));
    await tester.pumpAndSettle();
    expect(find.text('Fraise'), findsNothing);

    // Changing the sort order must also preserve the query.
    await tester.tap(find.byIcon(Icons.sort));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alphabet'));
    await tester.pumpAndSettle();
    expect(find.text('Fraise'), findsNothing);
  });

  testWidgets('selected month survives switching tabs', (WidgetTester tester) async {
    await pumpApp(tester);

    final Map<String, dynamic> months =
        json.decode(await rootBundle.loadString('assets/json/months.json')) as Map<String, dynamic>;
    final currentMonth = DateTime.now().month;
    final previousMonth = currentMonth == 1 ? 12 : currentMonth - 1;
    final shortLabel = months['$previousMonth']['shortLbl'] as String;

    expect(find.text(shortLabel), findsOneWidget);
    await tester.tap(find.text(shortLabel));
    await tester.pumpAndSettle();

    final BuildContext context = tester.element(find.byType(Scaffold));
    final Color selectedColor = Theme.of(context).colorScheme.onPrimary;
    expect(tester.widget<Text>(find.text(shortLabel)).style?.color, selectedColor);

    await tester.tap(find.text('Liste'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calendrier'));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.text(shortLabel)).style?.color, selectedColor);
  });

  testWidgets('layout supports large text scale without overflow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await pumpApp(tester);
    expect(tester.takeException(), isNull);

    final fruitsY = tester.getCenter(find.text('Fruits')).dy;
    expect(tester.getCenter(find.text('Légumes')).dy, closeTo(fruitsY, 0.1));
    expect(tester.getCenter(find.text('Céréales')).dy, closeTo(fruitsY, 0.1));

    await tester.tap(find.text('Liste'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
