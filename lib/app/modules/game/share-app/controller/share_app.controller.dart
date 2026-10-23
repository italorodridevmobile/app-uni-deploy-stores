import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/data/models/game/share_app.model.dart';
import 'package:app_colabora_unimedjp/app/data/repository/game/share_app.repository.dart';
import 'package:app_colabora_unimedjp/app/data/utils/statuscode_validator.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/snackbar_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/app_version_check.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../utils/components/alerts/popup_app.component.dart';

class ShareAppController extends GetxController {
  final ShareAppRepository repo = ShareAppRepository();

  final TextEditingController matriculateCtrl = TextEditingController();
  final TextEditingController referralCodeCtrl = TextEditingController();

  final Rxn<ShareAppModel> lastInvite = Rxn<ShareAppModel>();
  final RxList<MyShareModel> myShares = <MyShareModel>[].obs;
  final RxBool isSharing = false.obs;
  final RxBool isValidating = false.obs;

  @override
  void onReady() {
    super.onReady();
    loadMyShares();
  }

  @override
  void onClose() {
    matriculateCtrl.dispose();
    referralCodeCtrl.dispose();
    super.onClose();
  }

  // ---- Convidar colega ---------------------------------------------------

  Future<void> shareApp() async {
    final matriculate = matriculateCtrl.text.trim();
    if (matriculate.isEmpty) {
      await SnackbarAppComponent.show(
        Get.context!,
        text: 'Informe a matrícula do colega',
      );
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    isSharing.value = true;
    try {
      final Response res = await repo.postShareApp(matriculate: matriculate);
      await AuthStatusCode.getStatus(
        res,
        (_) async {
          lastInvite.value = ShareAppModel.fromJson(
            Map<String, dynamic>.from(res.body),
          );
          matriculateCtrl.clear();
          loadMyShares();
        },
        (error) async {
          await SnackbarAppComponent.show(Get.context!, text: error);
        },
      );
    } finally {
      isSharing.value = false;
    }
  }

  /// Mensagem enviada ao colega. Sem link configurado no backend, usa as lojas.
  String buildShareMessage(ShareAppModel invite) {
    final firstName = (invite.inviteeName ?? '').trim().split(' ').first;
    final greeting = firstName.isEmpty ? 'Olá!' : 'Olá, $firstName!';
    final shareLink = invite.shareLink ?? '';
    final link = shareLink.isNotEmpty
        ? shareLink
        : 'Android: ${AppVersionChecker.androidStoreUrl}\n'
              'iPhone: ${AppVersionChecker.iosStoreUrl}';

    return '$greeting Baixe o app Colabora da Unimed JP:\n$link\n\n'
        'Depois do primeiro acesso, abra "Compartilhar app" no menu e valide '
        'meu código de indicação: ${invite.referralCode ?? ''}';
  }

  Future<void> sendByWhatsApp(ShareAppModel invite) async {
    final text = Uri.encodeComponent(buildShareMessage(invite));
    final uri = Uri.parse('https://wa.me/?text=$text');
    final opened =
        await canLaunchUrl(uri) &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) {
      await copyInvite(invite);
    }
  }

  Future<void> copyInvite(ShareAppModel invite) async {
    await Clipboard.setData(ClipboardData(text: buildShareMessage(invite)));
    await SnackbarAppComponent.show(
      Get.context!,
      text: 'Convite copiado! Cole na conversa com seu colega.',
    );
  }

  void showQrCode() {
    AppVersionChecker.showShareAppBottomSheet();
  }

  // ---- Validar codigo recebido -------------------------------------------

  Future<void> validateShare() async {
    final code = referralCodeCtrl.text.trim().toUpperCase();
    if (code.isEmpty) {
      await SnackbarAppComponent.show(
        Get.context!,
        text: 'Informe o código de indicação',
      );
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    isValidating.value = true;
    try {
      final Response res = await repo.postValidateShare(referralCode: code);
      await AuthStatusCode.getStatus(
        res,
        (_) async {
          referralCodeCtrl.clear();
          final result = ValidateShareModel.fromJson(
            Map<String, dynamic>.from(res.body),
          );
          final sharerName = (result.sharerName ?? '').trim();
          await PopupAppComponent.show(
            Get.context!,
            titleText: 'Compartilhamento validado!',
            contentText: sharerName.isEmpty
                ? 'Obrigado por validar o código de indicação.'
                : 'Obrigado! $sharerName ganhou ${result.pointsCredited ?? 10} '
                      'pontos por indicar o app para você.',
            titleButton: 'Fechar',
            colorTitle: AppColor.pantone348C,
            colorText: AppColor.pantone348C,
          );
        },
        (error) async {
          await SnackbarAppComponent.show(Get.context!, text: error);
        },
      );
    } finally {
      isValidating.value = false;
    }
  }

  // ---- Meus convites -----------------------------------------------------

  Future<void> loadMyShares() async {
    try {
      final Response res = await repo.getMyShares();
      if (res.statusCode == 200 && res.body is List) {
        myShares.assignAll(
          (res.body as List)
              .map((e) => MyShareModel.fromJson(Map<String, dynamic>.from(e)))
              .toList(),
        );
      }
    } catch (_) {
      // historico e secundario na tela; falha aqui nao deve bloquear o convite
    }
  }
}
