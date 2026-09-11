import 'package:flutter/material.dart';

enum LevelRankingEnum {
  iniciante(
    0,
    'INICIANTE',
    'Iniciante',
    Color(0xFF9E9E9E),
  ),
  bronze(
    2060,
    'BRONZE',
    'Bronze',
    Color(0xFFCD7F32),
  ),
  prata(
    2884,
    'PRATA',
    'Prata',
    Color(0xFFC0C0C0),
  ),
  ouro(
    3296,
    'OURO',
    'Ouro',
    Color(0xFFFFD700),
  );

  final int minPoints;
  final String key;
  final String label;
  final Color color;

  const LevelRankingEnum(
    this.minPoints,
    this.key,
    this.label,
    this.color,
  );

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