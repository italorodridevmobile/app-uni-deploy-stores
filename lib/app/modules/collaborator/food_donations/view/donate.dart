import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/collaborator/food_donation.model.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/donate.controller.dart';
import '../enums/food_donation_status.enum.dart';
import 'components/barcode_scanner.sheet.dart';
import 'components/food_donation_badge.component.dart';
import 'components/food_donation_format.dart';
import 'components/variant_picker.sheet.dart';

class DonatePage extends GetView<DonateController> {
  const DonatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Campanhas solidárias',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          final campaign = controller.campaign.value;
          if (controller.error.value) {
            return ErrorScreen(tryAgainFunction: controller.load);
          }
          if (campaign == null) {
            return const Center(child: ProgressAppComponent());
          }
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    _header(campaign),
                    const SizedBox(height: 20),
                    _sectionTitle('O que a campanha precisa'),
                    const SizedBox(height: 8),
                    for (final requirement in campaign.requirements)
                      _requirement(requirement),
                    const SizedBox(height: 20),
                    if (campaign.openForDonations) ..._donationForm(context),
                  ],
                ),
              ),
              if (campaign.openForDonations) _submitBar(),
            ],
          );
        }),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return TextAppComponent(
      value: text,
      fontSize: 15,
      fontWeight: FontWeight.w800,
      color: AppColor.pantone7722C,
    );
  }

  Widget _header(FoodCampaignModel campaign) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextAppComponent(
          value: campaign.name ?? '',
          fontWeight: FontWeight.w800,
          fontFamily: AppFont.UnimedSlab,
          color: AppColor.pantone7722C,
          fontSize: 20,
        ),
        const SizedBox(height: 4),
        TextAppComponent(
          value:
              '${FoodDonationFormat.date(campaign.startDate)} a '
              '${FoodDonationFormat.date(campaign.endDate)}',
          fontSize: 12,
          color: AppColor.neutral1,
        ),
        if ((campaign.description ?? '').isNotEmpty) ...[
          const SizedBox(height: 10),
          TextAppComponent(
            value: campaign.description!,
            fontSize: 13,
            color: AppColor.pantone7722C,
          ),
        ],
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColor.highlight8,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextAppComponent(
            value: campaign.openForDonations
                ? 'Registre aqui o que vai doar e entregue os alimentos no ponto '
                      'de coleta. Os pontos são creditados quando a equipe '
                      'confirmar o que foi recebido.'
                      '${campaign.needBonusPercent > 0 ? ' Itens marcados como "Precisando" rendem ${campaign.needBonusPercent}% a mais.' : ''}'
                : 'Esta campanha não está recebendo doações no momento.',
            fontSize: 12,
            color: AppColor.pantone7722C,
          ),
        ),
      ],
    );
  }

  Widget _requirement(FoodRequirementModel item) {
    final percent = (item.progressPercent / 100).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextAppComponent(
                  value: item.foodItemName ?? '',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColor.pantone7722C,
                ),
              ),
              FoodDonationBadgeComponent(
                status: FoodDonationStatusEnum.need(item.needStatus),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 6,
              color: AppColor.pantone348C,
              backgroundColor: AppColor.neutral3,
            ),
          ),
          const SizedBox(height: 4),
          TextAppComponent(
            value:
                '${FoodDonationFormat.quantity(item.receivedQuantity, item.unitLabel)} de '
                '${FoodDonationFormat.quantity(item.requiredQuantity, item.unitLabel)}'
                '${item.remainingQuantity > 0 ? ' · faltam ${FoodDonationFormat.quantity(item.remainingQuantity, item.unitLabel)}' : ''}',
            fontSize: 12,
            color: AppColor.neutral1,
          ),
        ],
      ),
    );
  }

  List<Widget> _donationForm(BuildContext context) {
    return [
      _sectionTitle('Sua doação'),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              style: _outlinedStyle(),
              onPressed: () => _scan(context),
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Ler código'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Obx(
              () => OutlinedButton.icon(
                style: _outlinedStyle(),
                onPressed: controller.isLoadingVariants.value
                    ? null
                    : () => _pick(context),
                icon: const Icon(Icons.list_alt),
                label: Text(
                  controller.isLoadingVariants.value
                      ? 'Carregando...'
                      : 'Escolher na lista',
                ),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Obx(
        () => controller.cart.isEmpty
            ? TextAppComponent(
                value:
                    'Nenhum produto adicionado. Leia o código de barras da '
                    'embalagem ou escolha o produto na lista.',
                fontSize: 12,
                color: AppColor.neutral1,
              )
            : Column(children: [for (final e in controller.cart) _cartItem(e)]),
      ),
      const SizedBox(height: 12),
      TextField(
        maxLength: 500,
        maxLines: 3,
        minLines: 1,
        decoration: InputDecoration(
          labelText: 'Observações (opcional)',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onChanged: (value) => controller.notes = value,
      ),
    ];
  }

  ButtonStyle _outlinedStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColor.pantone348C,
      side: const BorderSide(color: AppColor.pantone348C),
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _cartItem(DonationCartItem item) {
    final variant = item.variant;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.neutral3),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextAppComponent(
                  value: variant.displayName,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColor.pantone7722C,
                ),
                TextAppComponent(
                  value: FoodDonationFormat.quantity(
                    (variant.quantityPerPackage ?? 0) * item.packages,
                    variant.itemUnitLabel,
                  ),
                  fontSize: 12,
                  color: AppColor.neutral1,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Diminuir',
            icon: Icon(
              item.packages == 1 ? Icons.delete_outline : Icons.remove,
              color: AppColor.pantone348C,
            ),
            onPressed: () => controller.changePackages(item, item.packages - 1),
          ),
          TextAppComponent(
            value: '${item.packages}',
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColor.pantone7722C,
          ),
          IconButton(
            tooltip: 'Aumentar',
            icon: const Icon(Icons.add, color: AppColor.pantone348C),
            onPressed: () => controller.changePackages(item, item.packages + 1),
          ),
        ],
      ),
    );
  }

  Widget _submitBar() {
    return Obx(() {
      final empty = controller.cart.isEmpty;
      final estimated = controller.estimatedPoints;
      return Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColor.neutral3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (estimated > 0) ...[
              TextAppComponent(
                value: 'Estimativa: ~$estimated pontos',
                fontSize: 12,
                color: AppColor.neutral1,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
            ],
            ButtonAppComponent(
              label: controller.isSubmitting.value
                  ? 'Enviando...'
                  : 'Registrar doação',
              color: AppColor.pantone348C,
              textColor: Colors.white,
              onPressed: empty || controller.isSubmitting.value
                  ? null
                  : controller.submit,
            ),
          ],
        ),
      );
    });
  }

  Future<void> _scan(BuildContext context) async {
    final code = await BarcodeScannerSheet.show(context);
    if (code == null) return;
    final error = await controller.addByBarcode(code);
    if (error != null) _snack(error);
  }

  Future<void> _pick(BuildContext context) async {
    final loadError = await controller.loadVariants();
    if (loadError != null) {
      if (loadError.isNotEmpty) _snack(loadError);
      return;
    }
    if (!context.mounted) return;
    final variant = await VariantPickerSheet.show(context, controller.variants);
    if (variant == null) return;
    final error = controller.addVariant(variant);
    if (error != null) _snack(error);
  }

  void _snack(String text) {
    SnackbarAppComponent.show(Get.context!, text: text);
  }
}
