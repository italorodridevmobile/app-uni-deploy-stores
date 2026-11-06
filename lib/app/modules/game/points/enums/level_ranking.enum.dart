import 'package:flutter/material.dart';
import '../../../../config/colors/colors.dart';

enum LevelRankingEnum {
  iniciante(0, 'INICIANTE', 'Iniciante', AppColor.neutral2),
  bronze(2060, 'BRONZE', 'Bronze', AppColor.pantone1585C),
  prata(2884, 'PRATA', 'Prata', AppColor.pantone382C),
  ouro(3296, 'OURO', 'Ouro', AppColor.pantone348C);

  final int minPoints;
  final String key;
  final String label;
  final Color color;

  const LevelRankingEnum(this.minPoints, this.key, this.label, this.color);

  static LevelRankingEnum fromKey(String key) =>
      LevelRankingEnum.values.firstWhere(
        (e) => e.key == key,
        orElse: () => LevelRankingEnum.iniciante,
      );

  static LevelRankingEnum fromPoints(int points) {
    if (points >= 3296) return LevelRankingEnum.ouro;
    if (points >= 2884) return LevelRankingEnum.prata;
    if (points >= 2060) return LevelRankingEnum.bronze;
    return LevelRankingEnum.iniciante;
  }
}
