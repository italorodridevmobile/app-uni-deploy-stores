import 'dart:convert';

class ConquestFormatter {
  static String buildDescriptionJson({
    required String text,
    Map<String, dynamic>? extra,
  }) {
    return jsonEncode({
      "text": text,
      "extra": extra ?? {},
    });
  }

  static Map<String, dynamic> decodeDescription(String raw) {
    return jsonDecode(raw);
  }
}