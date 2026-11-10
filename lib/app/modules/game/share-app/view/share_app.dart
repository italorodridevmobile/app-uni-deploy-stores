import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../data/models/game/share_app.model.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/share_app.controller.dart';

class ShareAppPage extends GetView<ShareAppController> {
  const ShareAppPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: Size(double.infinity, 0),
          child: ToolbarAppComponent(
            onPressedMenu: () {},
            title: "Compartilhar app",
          ),
        ),
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextAppComponent(
                  value: 'Indique o app \npara um colega',
                  color: AppColor.pantone348C,
                  fontSize: 24,
                  fontFamily: AppFont.UnimedSlab,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                TextAppComponent(
                  fontWeight: FontWeight.w400,
                  fontSize: 16,
                  textAlign: TextAlign.center,
                  fontFamily: AppFont.UnimedSans,
                  color: AppColor.pantone7722C,
                  value:
                      'Informe a matrícula de um colega que ainda não usa o app. '
                      'Quando o colega validar seu código de indicação, você ganha 10 pontos!',
                ),
                const SizedBox(height: 24),
                _buildInviteSection(),
                Obx(() {
                  final invite = controller.lastInvite.value;
                  return invite == null
                      ? const SizedBox.shrink()
                      : _buildInviteCard(invite);
                }),
                const SizedBox(height: 12),
                Center(
                  child: TextButton.icon(
                    onPressed: controller.showQrCode,
                    icon: Icon(Icons.qr_code, color: AppColor.pantone348C),
                    label: TextAppComponent(
                      value: 'Mostrar QR Code do app',
                      color: AppColor.pantone348C,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Divider(color: AppColor.neutral3),
                const SizedBox(height: 16),
                _buildValidateSection(),
                Obx(() => controller.myShares.isEmpty
                    ? const SizedBox.shrink()
                    : _buildMySharesSection()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String value) {
    return TextAppComponent(
      value: value,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: AppColor.pantone7722C,
    );
  }

  Widget _buildInviteSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle('Convidar colega'),
        const SizedBox(height: 12),
        InputTextAppComponent(
          textEditingController: controller.matriculateCtrl,
          hintText: 'Matrícula do colega',
          textInputType: TextInputType.number,
          textInputAction: TextInputAction.done,
          borderColor: AppColor.light,
          fillColor: AppColor.neutral3,
          maxLength: 50,
          onSubmitted: (_) => controller.shareApp(),
        ),
        const SizedBox(height: 12),
        Obx(
          () => ButtonAppComponent(
            label: controller.isSharing.value ? 'Gerando convite...' : 'Gerar convite',
            borderRadius: 12,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
            onPressed: controller.isSharing.value ? null : controller.shareApp,
          ),
        ),
      ],
    );
  }

  Widget _buildInviteCard(ShareAppModel invite) {
    final inviteeName = (invite.inviteeName ?? '').trim();
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColor.highlight8,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextAppComponent(
            value: inviteeName.isEmpty
                ? 'Convite criado!'
                : 'Convite criado para $inviteeName',
            textAlign: TextAlign.center,
            color: AppColor.pantone7722C,
            fontWeight: FontWeight.w500,
          ),
          const SizedBox(height: 12),
          TextAppComponent(
            value: 'Código de indicação',
            textAlign: TextAlign.center,
            color: AppColor.neutral1,
            fontSize: 13,
          ),
          SelectableText(
            invite.referralCode ?? '',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: 6,
              color: AppColor.pantone348C,
            ),
          ),
          const SizedBox(height: 16),
          ButtonAppComponent(
            label: 'Enviar pelo WhatsApp',
            borderRadius: 12,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
            onPressed: () => controller.sendByWhatsApp(invite),
          ),
          const SizedBox(height: 10),
          ButtonOutlineAppComponent(
            label: 'Copiar convite',
            borderRadius: 12,
            outlineColor: AppColor.pantone348C,
            textColor: AppColor.pantone348C,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
            onPressed: () => controller.copyInvite(invite),
          ),
        ],
      ),
    );
  }

  Widget _buildValidateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle('Recebeu um convite?'),
        const SizedBox(height: 4),
        TextAppComponent(
          value: 'Digite o código de indicação que seu colega enviou.',
          color: AppColor.neutral1,
          fontSize: 14,
        ),
        const SizedBox(height: 12),
        InputTextAppComponent(
          textEditingController: controller.referralCodeCtrl,
          hintText: 'Código de indicação',
          textInputAction: TextInputAction.done,
          borderColor: AppColor.light,
          fillColor: AppColor.neutral3,
          maxLength: 10,
          onSubmitted: (_) => controller.validateShare(),
        ),
        const SizedBox(height: 12),
        Obx(
          () => ButtonAppComponent(
            label: controller.isValidating.value
                ? 'Validando...'
                : 'Validar compartilhamento',
            borderRadius: 12,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
            onPressed:
                controller.isValidating.value ? null : controller.validateShare,
          ),
        ),
      ],
    );
  }

  Widget _buildMySharesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Divider(color: AppColor.neutral3),
        const SizedBox(height: 16),
        _sectionTitle('Meus convites'),
        const SizedBox(height: 8),
        ...controller.myShares.map(
          (item) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: TextAppComponent(
              value: (item.inviteeName ?? '').isEmpty
                  ? (item.referralCode ?? '')
                  : item.inviteeName!,
              color: AppColor.pantone7722C,
              fontWeight: FontWeight.w500,
            ),
            subtitle: (item.inviteeSector ?? '').isEmpty
                ? null
                : TextAppComponent(
                    value: item.inviteeSector!,
                    color: AppColor.neutral1,
                    fontSize: 13,
                  ),
            trailing: _statusChip(item.validated),
          ),
        ),
      ],
    );
  }

  Widget _statusChip(bool validated) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: validated ? AppColor.highlight8 : AppColor.neutral4,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextAppComponent(
        value: validated ? '+10 pontos' : 'Aguardando',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: validated ? AppColor.pantone348C : AppColor.neutral1,
      ),
    );
  }
}
