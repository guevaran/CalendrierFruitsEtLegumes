import 'dart:convert';
import 'package:flutter/services.dart';

Future<Map<String, dynamic>> getDataFromJsonFile(String fileName) async {
  return json.decode(await rootBundle.loadString('assets/json/$fileName.json'));
}

String formatForSearch(String str) {
  var withDia = 'ÀÁÂÃÄÅàáâãäåÒÓÔÕÕÖØòóôõöøÈÉÊËèéêëðÇçÐÌÍÎÏìíîïÙÚÛÜùúûüÑñŠšŸÿýŽž';
  var withoutDia = 'AAAAAAaaaaaaOOOOOOOooooooEEEEeeeeeCcDIIIIiiiiUUUUuuuuNnSsYyyZz';

  for (int i = 0; i < withDia.length; i++) {
    str = str.replaceAll(withDia[i], withoutDia[i]);
  }

  return str.toLowerCase();
}

int compareLabelsAlphabetically(String a, String b) {
  final normalized = formatForSearch(a).compareTo(formatForSearch(b));
  return normalized != 0 ? normalized : a.compareTo(b);
}
