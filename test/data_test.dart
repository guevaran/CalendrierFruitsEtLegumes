import 'dart:convert';
import 'dart:io';

import 'package:calendrier_fruits_et_legumes/utils.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('fruits.json has valid entries and bundled images', () async {
    final Map<String, dynamic> fruits =
        json.decode(await rootBundle.loadString('assets/json/fruits.json'));

    expect(fruits, isNotEmpty);
    for (final entry in fruits.entries) {
      final fruit = entry.value as Map<String, dynamic>;
      expect(fruit['id'], entry.key, reason: 'id mismatch for ${entry.key}');
      expect((fruit['label'] as String?)?.isNotEmpty, isTrue, reason: entry.key);
      expect(fruit['type'], isIn(<String>['fruit', 'legume', 'cereale']), reason: entry.key);
      expect((fruit['description'] as String?)?.isNotEmpty, isTrue, reason: entry.key);
      expect(fruit['months'], isA<List<dynamic>>(), reason: entry.key);

      final months = (fruit['months'] as List<dynamic>).cast<String>();
      for (final month in months) {
        expect(int.tryParse(month), inInclusiveRange(1, 12), reason: '${entry.key}: $month');
      }
      expect(months.toSet().length, months.length, reason: '${entry.key}: duplicate month');

      final imgPath = fruit['img_path'] as String?;
      if (imgPath != null) {
        expect(File('assets/imgs/$imgPath').existsSync(), isTrue, reason: '${entry.key}: missing $imgPath');
      }
    }
  });

  test('months.json defines all twelve months', () async {
    final Map<String, dynamic> months =
        json.decode(await rootBundle.loadString('assets/json/months.json'));

    for (var i = 1; i <= 12; i++) {
      final month = months['$i'] as Map<String, dynamic>?;
      expect(month, isNotNull, reason: 'missing month $i');
      expect(month!['id'], '$i');
      expect((month['shortLbl'] as String?)?.isNotEmpty, isTrue);
      expect((month['label'] as String?)?.isNotEmpty, isTrue);
    }
  });

  test('formatForSearch lowercases and strips diacritics', () {
    expect(formatForSearch('Échalotte'), 'echalotte');
    expect(formatForSearch('FRAISE'), 'fraise');
    expect(formatForSearch('Cœur'), 'cœur');
  });

  test('compareLabelsAlphabetically ignores accents and case', () {
    expect(compareLabelsAlphabetically('Échalote', 'Tournesol'), lessThan(0));
    expect(compareLabelsAlphabetically('Épinard', 'Tournesol'), lessThan(0));
    expect(compareLabelsAlphabetically('Châtaigne', 'Chou rouge'), lessThan(0));
    expect(compareLabelsAlphabetically('fraise', 'Framboise'), lessThan(0));
  });
}
