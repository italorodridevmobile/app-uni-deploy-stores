import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:flutter/material.dart';

class CardRankingSetorial extends StatelessWidget {
  CardRankingSetorial({
    super.key,
    required this.position,
    required this.score,
    required this.name,
    required this.isVisibleLevel,
  });

  final int position;
  final int score;
  final String name;
  bool isVisibleLevel;

  Color? getColorPosition() {
    switch (position) {
      case 1:
        return AppColor.success;
      case 2:
        return AppColor.primary;
      case 3:
        return AppColor.secondary;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: 50),
      child: Row(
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
                position.toString(),
                style: position < 4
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
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 16,
                fontFamily: AppFont.UnimedSlab,
                color: AppColor.highlight10,
              ),
            ),
          ),
          Text(
            score.toString(),
            style: TextStyle(
              color: AppColor.highlight9,
              fontSize: 24,
              fontFamily: AppFont.UnimedSlab,
            ),
          ),
        ],
      ),
    );
  }
}
