import 'package:flutter/material.dart';

import '../../../config/colors/colors.dart';
import '../../../config/fonts/fonts.dart';

/// Medalha de nível do ranking (bronze, prata, ouro). As faixas de pontos
/// vêm do backend (tb_config_medal); aqui é só a aparência.
enum TierMedal {
  iniciante('Iniciante', AppColor.neutral1, AppColor.neutral4),
  bronze('Bronze', Color(0xFF9C5B2E), Color(0xFFF6E3D3)),
  prata('Prata', Color(0xFF6E7378), Color(0xFFE9ECEE)),
  ouro('Ouro', Color(0xFFB8860B), Color(0xFFFFF3C4));

  const TierMedal(this.label, this.color, this.background);

  final String label;
  final Color color;
  final Color background;

  /// [key] como o backend devolve: OURO / PRATA / BRONZE (null = sem medalha).
  static TierMedal fromKey(String? key) {
    switch (key?.toUpperCase()) {
      case 'OURO':
        return TierMedal.ouro;
      case 'PRATA':
        return TierMedal.prata;
      case 'BRONZE':
        return TierMedal.bronze;
      default:
        return TierMedal.iniciante;
    }
  }
}

class TierBadgeComponent extends StatelessWidget {
  const TierBadgeComponent({super.key, required this.level, this.large = false});

  /// OURO / PRATA / BRONZE ou null.
  final String? level;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final medal = TierMedal.fromKey(level);
    final iconSize = large ? 22.0 : 16.0;

    return Semantics(
      label: 'Nível ${medal.label}',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: large ? 12 : 8,
          vertical: large ? 6 : 4,
        ),
        decoration: BoxDecoration(
          color: medal.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: medal.color.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Icon(
              medal == TierMedal.iniciante
                  ? Icons.emoji_events_outlined
                  : Icons.workspace_premium,
              size: iconSize,
              color: medal.color,
            ),
            Text(
              medal.label,
              style: TextStyle(
                color: medal.color,
                fontSize: large ? 15 : 12,
                fontWeight: FontWeight.w800,
                fontFamily: AppFont.UnimedSlab,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
