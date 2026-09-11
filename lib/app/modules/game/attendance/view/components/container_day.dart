import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/game/attendance/model/types_attendance.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/text_app.component.dart';
import 'package:flutter/material.dart';

class ContainerDay extends StatelessWidget {
  ContainerDay({
    super.key,
    required this.text,
    this.statusDay,
    this.isHeader = false,
  });

  final String text;
  final StatusRoutineUser? statusDay;
  final bool isHeader;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: statusDay != null
          ? BoxDecoration(
              color: statusDay!.toColor(),
              borderRadius: BorderRadius.circular(20),
            )
          : null,
      child: Center(
        child: TextAppComponent(
          value: text,
          color: statusDay != null
              ? AppColor.background
              : AppColor.pantone7722C,
          fontSize: 16,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.w600,
          fontFamily: AppFont.UnimedSans,
        ),
      ),
    );
  }
}
