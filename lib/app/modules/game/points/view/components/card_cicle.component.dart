import 'package:flutter/material.dart';
import '../../../../../config/colors/colors.dart';
import '../../../../utils/components/text_app.component.dart';

class CardCycleComponent extends StatelessWidget {
  final String title;
  final String period;

  CardCycleComponent({required this.title, required this.period});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.pantone382C,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(Icons.calendar_month_outlined, color: AppColor.pantone7722C),
          SizedBox(height: 8),
          TextAppComponent(
            value: period,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppColor.pantone7722C,
          ),
          TextAppComponent(
            value: title,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColor.pantone7722C,
          ),
        ],
      ),
    );
  }
}
