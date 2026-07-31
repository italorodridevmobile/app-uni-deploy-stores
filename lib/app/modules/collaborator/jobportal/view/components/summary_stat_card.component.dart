import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../utils/components/text_app.component.dart';

class SummaryStatCardComponent extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final VoidCallback? onTap;

  const SummaryStatCardComponent({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        width: 150,
        height: 200,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColor.neutral3),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: AppColor.pantone348C,
              size: 22,
            ),
            const SizedBox(height: 12),
            TextAppComponent(
              value: value,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              fontFamily: AppFont.UnimedSlab,
              color: AppColor.pantone7722C,
            ),
            const SizedBox(height: 4),
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: TextAppComponent(
                  value: label,
                  fontSize: 12,
                  color: AppColor.neutral1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}