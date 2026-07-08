import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../utils/components/text_app.component.dart';

class InfoTile extends StatelessWidget {
  final IconData icon;
  final String text;

  const InfoTile({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColor.pantone348C),
          SizedBox(width: 8),
          Expanded(
            child: TextAppComponent(
              value: text,
              fontSize: 14,
              color: AppColor.neutral1,
            ),
          ),
        ],
      ),
    );
  }
}