import 'dart:convert';

import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';

import '../../../points/enums/level_ranking.enum.dart';

class CardRankingIndividual extends StatelessWidget {
  CardRankingIndividual({
    super.key,
    required this.position,
    required this.score,
    required this.name,
    required this.sector,
    required this.photo,
    required this.isVisibleLevel,
  });

  final int position;
  final int score;
  final String name;
  final String sector;
  final String? photo;
  bool isVisibleLevel;

  Color? getColorPosition() {
    if (score >= LevelRankingEnum.fromKey('INICIANTE').minPoints) {
      return null;
    }
    if (score >= LevelRankingEnum.fromKey('BRONZE').minPoints) {
      return AppColor.secondary;
    }

    if (score >= LevelRankingEnum.fromKey('PRATA').minPoints) {
      return AppColor.primary;
    }

    if (score >= LevelRankingEnum.fromKey('OURO').minPoints) {
      return AppColor.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 14,
      children: [
        Container(
          width: 31,
          height: 31,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            color: getColorPosition(),
          ),
          child: Center(
            child: Text(
              "$position",
              style: score <= LevelRankingEnum.fromKey('INICIANTE').minPoints
                  ? TextStyle(
                      color: AppColor.background,
                      fontFamily: AppFont.UnimedSlab,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    )
                  : TextStyle(
                      color: AppColor.highlight9,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
            ),
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadiusGeometry.circular(50),
          child: photo == null
              ? Image.asset("assets/images/avatar.png", width: 50, height: 50)
              : Image.memory(base64Decode(photo!), width: 50, height: 50),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: AppFont.UnimedSlab,
                  color: AppColor.pantone7722C,
                ),
              ),
              Text(
                sector,
                style: TextStyle(
                  fontSize: 13,
                  fontFamily: AppFont.UnimedSlab,
                  fontWeight: FontWeight.w600,
                  color: AppColor.highlight9,
                ),
              ),
            ],
          ),
        ),
        isVisibleLevel
            ? Container(
                padding: EdgeInsets.all(5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: AppColor.pantone382C,
                ),
                child: TextComponent(
                  value: LevelRankingEnum.fromPoints(score).label,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  fontFamily: AppFont.UnimedSlab,
                  color: AppColor.pantone7722C,
                ),
              )
            : Text(
                score.toString(),
                style: TextStyle(
                  color: AppColor.highlight9,
                  fontSize: 24,
                  fontFamily: AppFont.UnimedSlab,
                ),
              ),
      ],
    );
  }
}
