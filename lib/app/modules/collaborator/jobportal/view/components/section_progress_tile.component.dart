import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../utils/components/text_app.component.dart';

class SectionProgressTileComponent extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool filled;
  final VoidCallback onTap;

  const SectionProgressTileComponent({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColor.neutral3),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColor.pantone348C.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColor.pantone348C, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextAppComponent(
                    value: title,
                    fontWeight: FontWeight.w700,
                    color: AppColor.pantone7722C,
                    fontSize: 14,
                  ),
                  TextAppComponent(
                    value: subtitle,
                    fontSize: 12,
                    color: AppColor.neutral1,
                  ),
                ],
              ),
            ),
            Icon(
              filled ? Icons.check_circle : Icons.chevron_right,
              color: filled ? AppColor.pantone382C : AppColor.neutral2,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
