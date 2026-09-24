import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../utils/components/text_app.component.dart';

class SkillChipComponent extends StatelessWidget {
  final String label;
  final VoidCallback? onRemove;
  final bool selected;
  final VoidCallback? onTap;

  const SkillChipComponent({
    super.key,
    required this.label,
    this.onRemove,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.only(
          left: 14,
          right: onRemove != null ? 6 : 14,
          top: 8,
          bottom: 8,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColor.pantone348C : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColor.pantone348C : AppColor.neutral3,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: TextAppComponent(
                value: label,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColor.pantone7722C,
              ),
            ),
            if (onRemove != null) ...[
              const SizedBox(width: 4),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onRemove,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: selected ? Colors.white : AppColor.neutral1,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
