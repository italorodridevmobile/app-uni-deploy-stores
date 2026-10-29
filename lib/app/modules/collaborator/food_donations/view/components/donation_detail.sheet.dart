import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/collaborator/food_donation.model.dart';
import '../../../../utils/components/button_app.component.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../controller/food_donations.controller.dart';
import '../../enums/food_donation_status.enum.dart';
import 'food_donation_badge.component.dart';
import 'food_donation_format.dart';

/// Modal com o detalhe da doação: itens declarados x aceitos, moedas e
/// motivos de recusa/estorno. Doações pendentes podem ser canceladas.
class DonationDetailSheet extends StatelessWidget {
  final DonationModel data;
  final FoodDonationsController controller;

  const DonationDetailSheet({
    super.key,
    required this.data,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          // useSafeArea do showModalBottomSheet não protege a borda inferior.
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                _handle(),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    children: [
                      FoodDonationBadgeComponent(
                        status: FoodDonationStatusEnum.donation(data.status),
                      ),
                      const SizedBox(height: 8),
                      TextAppComponent(
                        value: data.campaignName ?? '',
                        fontWeight: FontWeight.w800,
                        fontFamily: AppFont.UnimedSlab,
                        color: AppColor.pantone7722C,
                        fontSize: 20,
                      ),
                      const SizedBox(height: 4),
                      TextAppComponent(
                        value:
                            'Registrada em ${FoodDonationFormat.date(data.createdAt)}',
                        fontSize: 12,
                        color: AppColor.neutral1,
                      ),
                      const SizedBox(height: 16),
                      _pointsBox(),
                      ..._messages(),
                      const SizedBox(height: 16),
                      TextAppComponent(
                        value: 'Itens',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColor.pantone7722C,
                      ),
                      const SizedBox(height: 8),
                      for (final item in data.items) _item(item),
                      if (data.isPending) ...[
                        const SizedBox(height: 24),
                        ButtonOutlineAppComponent(
                          label: 'Cancelar doação',
                          outlineColor: AppColor.danger,
                          textColor: AppColor.danger,
                          onPressed: () => controller.cancelDonation(data),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _handle() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColor.neutral2,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _pointsBox() {
    final pending = data.isPending;
    final text = pending
        ? 'Estimativa: ${data.estimatedPoints ?? 0} moedas. O valor é '
              'creditado quando a equipe confirmar a entrega dos alimentos.'
        : '${data.pointsAwarded} moedas creditadas por esta doação.';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.highlight8,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.monetization_on_outlined, color: AppColor.pantone348C),
          const SizedBox(width: 10),
          Expanded(
            child: TextAppComponent(
              value: text,
              fontSize: 13,
              color: AppColor.pantone7722C,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _messages() {
    final messages = <(String, String?)>[
      ('Motivo da recusa', data.rejectionReason),
      ('Motivo do estorno', data.reversalReason),
      ('Observação da equipe', data.reviewNotes),
      ('Sua observação', data.notes),
    ].where((e) => e.$2 != null && e.$2!.trim().isNotEmpty);

    return [
      for (final (title, text) in messages) ...[
        const SizedBox(height: 12),
        TextAppComponent(
          value: title,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColor.neutral1,
        ),
        const SizedBox(height: 2),
        TextAppComponent(
          value: text!,
          fontSize: 13,
          color: AppColor.pantone7722C,
        ),
      ],
    ];
  }

  Widget _item(DonationItemModel item) {
    final accepted = item.acceptedPackages;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.neutral3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextAppComponent(
                  value: item.variantName ?? item.foodItemName ?? '',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColor.pantone7722C,
                ),
              ),
              FoodDonationBadgeComponent(
                status: FoodDonationStatusEnum.item(item.status),
              ),
            ],
          ),
          const SizedBox(height: 4),
          TextAppComponent(
            value:
                '${item.declaredPackages} embalagem(ns) · '
                '${FoodDonationFormat.quantity(item.declaredQuantity, item.unitLabel)}'
                '${accepted == null ? '' : ' · aceitas: $accepted'}',
            fontSize: 12,
            color: AppColor.neutral1,
          ),
          if (item.pointsAwarded > 0) ...[
            const SizedBox(height: 4),
            TextAppComponent(
              value: '+${item.pointsAwarded} moedas',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColor.pantone348C,
            ),
          ],
          if (item.rejectionReason != null &&
              item.rejectionReason!.isNotEmpty) ...[
            const SizedBox(height: 4),
            TextAppComponent(
              value: item.rejectionReason!,
              fontSize: 12,
              color: Colors.red.shade700,
            ),
          ],
        ],
      ),
    );
  }
}
