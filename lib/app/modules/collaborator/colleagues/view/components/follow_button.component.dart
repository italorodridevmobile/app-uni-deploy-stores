import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';

/// Botão "Seguir" (cheio) / "Seguindo" (contorno), estilo Instagram.
class FollowButtonComponent extends StatelessWidget {
  const FollowButtonComponent({
    super.key,
    required this.following,
    required this.onPressed,
    this.loading = false,
    this.expanded = false,
  });

  final bool following;
  final bool loading;
  final bool expanded;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = following ? 'Seguindo' : 'Seguir';
    final textStyle = TextStyle(
      fontFamily: AppFont.UnimedSans,
      fontWeight: FontWeight.w700,
      fontSize: 14,
    );
    final size = Size(expanded ? double.infinity : 104, 36);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));

    final child = AnimatedSwitcher(
      duration: const Duration(milliseconds: 150),
      child: Text(label, key: ValueKey(label)),
    );

    if (following) {
      return OutlinedButton(
        onPressed: loading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          foregroundColor: AppColor.pantone7722C,
          side: const BorderSide(color: AppColor.neutral2),
          textStyle: textStyle,
          shape: shape,
        ),
        child: child,
      );
    }

    return FilledButton(
      onPressed: loading ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: size,
        backgroundColor: AppColor.pantone348C,
        foregroundColor: Colors.white,
        textStyle: textStyle,
        shape: shape,
      ),
      child: child,
    );
  }
}
