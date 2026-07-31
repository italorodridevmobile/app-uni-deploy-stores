import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/jobportal/recommended_job.model.dart';
import '../../../../utils/components/text_app.component.dart';

class RecommendedJobCardComponent extends StatelessWidget {
  final RecommendedJobModel data;
  final VoidCallback onTap;

  const RecommendedJobCardComponent({
    super.key,
    required this.data,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: AppColor.pantone348C.withAlpha(15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColor.pantone382C.withAlpha(120)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextAppComponent(
                      value: data.job.cargo ?? '',
                      fontWeight: FontWeight.w800,
                      fontFamily: AppFont.UnimedSlab,
                      color: AppColor.pantone7722C,
                      fontSize: 16,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.pantone382C,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextAppComponent(
                      value: '${data.matchPercentage}% compatível',
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColor.pantone7722C,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TextAppComponent(
                value: '${data.job.area ?? ''} • ${data.job.setor ?? ''}',
                fontSize: 13,
                color: AppColor.pantone348C,
                fontWeight: FontWeight.w600,
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.auto_awesome, size: 16, color: AppColor.pantone348C),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextAppComponent(
                      value: data.compatibilityReason,
                      fontSize: 12,
                      color: AppColor.neutral1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
