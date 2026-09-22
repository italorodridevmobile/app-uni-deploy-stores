import 'package:flutter/material.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../text_app.component.dart';

class InfoListClearAppComponent extends StatelessWidget {
  final String message;

  const InfoListClearAppComponent({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 24.0,
          vertical: 16.0,
        ),
        child: TextAppComponent(
          value: message,
          textAlign: TextAlign.center,
          color: AppColor.pantone7722C,
          fontFamily: AppFont.UnimedSlab,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}