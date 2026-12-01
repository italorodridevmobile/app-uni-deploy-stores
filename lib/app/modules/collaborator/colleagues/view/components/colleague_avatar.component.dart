import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Foto redonda do colega: bytes, base64 ou o avatar padrão.
class ColleagueAvatarComponent extends StatelessWidget {
  const ColleagueAvatarComponent({
    super.key,
    this.base64,
    this.bytes,
    this.size = 50,
  });

  final String? base64;
  final Uint8List? bytes;
  final double size;

  @override
  Widget build(BuildContext context) {
    Uint8List? data = bytes;
    if (data == null && base64 != null && base64!.isNotEmpty) {
      try {
        data = base64Decode(base64!);
      } catch (_) {
        data = null;
      }
    }

    return ClipOval(
      child: data != null
          ? Image.memory(
              data,
              width: size,
              height: size,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => _fallback(),
            )
          : _fallback(),
    );
  }

  Widget _fallback() => Image.asset(
    'assets/images/avatar.png',
    width: size,
    height: size,
    fit: BoxFit.cover,
  );
}
