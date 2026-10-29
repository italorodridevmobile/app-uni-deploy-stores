import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/collaborator/food_donation.model.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../enums/food_donation_status.enum.dart';
import 'food_donation_badge.component.dart';
import 'food_donation_format.dart';

class DonationCardComponent extends StatelessWidget {
  final DonationModel data;
  final VoidCallback onTap;

  const DonationCardComponent({
    super.key,
    required this.data,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final packages = data.items.fold<int>(
      0,
      (sum, e) => sum + e.declaredPackages,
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
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FoodDonationBadgeComponent(
                      status: FoodDonationStatusEnum.donation(data.status),
                    ),
                    const SizedBox(height: 6),
                    TextAppComponent(
                      value: data.campaignName ?? '',
                      fontWeight: FontWeight.w800,
                      fontFamily: AppFont.UnimedSlab,
                      color: AppColor.pantone7722C,
                      fontSize: 15,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    TextAppComponent(
                      value:
                          '${FoodDonationFormat.date(data.createdAt)} · '
                          '$packages ${packages == 1 ? 'embalagem' : 'embalagens'}',
                      fontSize: 12,
                      color: AppColor.neutral1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _points(),
            ],
          ),
        ),
      ),
    );
  }

  /// Moedas creditadas; enquanto pendente, mostra a estimativa.
  Widget _points() {
    final pending = data.isPending;
    final value = pending ? data.estimatedPoints : data.pointsAwarded;
    if (value == null || (!pending && value == 0)) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        TextAppComponent(
          value: pending ? '~$value' : '+$value',
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: pending ? AppColor.neutral1 : AppColor.pantone348C,
        ),
        TextAppComponent(
          value: 'moedas',
          fontSize: 11,
          color: AppColor.neutral1,
        ),
      ],
    );
  }
}
