import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/collaborator/food_donation.model.dart';
import '../../../../utils/components/text_app.component.dart';
import 'food_donation_format.dart';

class CampaignCardComponent extends StatelessWidget {
  final FoodCampaignSummaryModel data;
  final VoidCallback onTap;

  const CampaignCardComponent({
    super.key,
    required this.data,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progress = data.progress;
    final percent = ((progress?.overallProgressPercent ?? 0) / 100).clamp(
      0.0,
      1.0,
    );

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: AppColor.highlight6.withAlpha(60),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextAppComponent(
                value: data.name ?? '',
                fontWeight: FontWeight.w800,
                fontFamily: AppFont.UnimedSlab,
                color: AppColor.pantone7722C,
                fontSize: 16,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.event_outlined,
                    size: 14,
                    color: AppColor.neutral1,
                  ),
                  const SizedBox(width: 4),
                  TextAppComponent(
                    value: 'Até ${FoodDonationFormat.date(data.endDate)}',
                    fontSize: 12,
                    color: AppColor.neutral1,
                  ),
                ],
              ),
              if (progress != null) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 8,
                    color: AppColor.pantone348C,
                    backgroundColor: AppColor.neutral3,
                  ),
                ),
                const SizedBox(height: 6),
                TextAppComponent(
                  value:
                      '${(percent * 100).round()}% arrecadado · '
                      '${progress.completeBasketsPossible} de '
                      '${progress.targetBaskets} cestas completas',
                  fontSize: 12,
                  color: AppColor.pantone7722C,
                  fontWeight: FontWeight.w600,
                ),
              ],
              if (data.mostNeededItems.isNotEmpty) ...[
                const SizedBox(height: 12),
                TextAppComponent(
                  value: 'Mais necessários',
                  fontSize: 12,
                  color: AppColor.neutral1,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final item in data.mostNeededItems)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColor.neutral3),
                        ),
                        child: TextAppComponent(
                          value: item,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColor.pantone7722C,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
