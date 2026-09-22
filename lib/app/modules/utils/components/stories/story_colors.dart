import 'package:flutter/material.dart';

/// Tenta interpretar [raw] como cor hexadecimal ("#RRGGBB", "RRGGBBAA",
/// "0xAARRGGBB"). Retorna null quando não parece uma cor (ex.: URL de
/// imagem ou texto qualquer), para o chamador decidir o fallback.
Color? parseStoryColor(String? raw) {
  if (raw == null) return null;
  var value = raw.trim();
  if (value.isEmpty) return null;

  if (value.startsWith('#')) {
    value = value.substring(1);
  } else if (value.startsWith('0x') || value.startsWith('0X')) {
    value = value.substring(2);
  } else if (!RegExp(r'^[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$').hasMatch(value)) {
    return null;
  }

  if (value.length == 6) value = 'FF$value';
  if (value.length != 8) return null;

  final intValue = int.tryParse(value, radix: 16);
  return intValue == null ? null : Color(intValue);
}
