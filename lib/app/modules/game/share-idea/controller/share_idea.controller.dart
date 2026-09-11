import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/data/repository/game/share_idea.repository.dart';
import 'package:app_colabora_unimedjp/app/data/utils/statuscode_validator.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/snackbar_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/e_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';

import '../../../../routers/app_routers.dart';
import '../../../utils/components/alerts/popup_app.component.dart';
import '../../../utils/components/alerts/popup_double_app.component.dart';

class ShareIdeaController extends GetxController {
  final ShareIdeaRepository repo = ShareIdeaRepository();
  TextEditingController editTextOpinionCtrl = TextEditingController();
  RxBool isCheckAnonymous = false.obs;
  ValueNotifier<int> stepsLoading = ValueNotifier(0);
  ValueNotifier<int> counterTextEvent = ValueNotifier(1000);

  showAlertConfirmation(
    BuildContext context, {
    required VoidCallback onCancel,
  }) async {
    if (editTextOpinionCtrl.text.isNotEmpty) {
      await PopupDoubleAppComponent.show(
        Get.context!,
        isWidgetDescription: true,
        imageUrl: '',
        titleText: 'Deseja enviar sua ideia?',
        contentText: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            TextComponent(
              textAlign: TextAlign.center,
              value: isCheckAnonymous.value == false
                  ? 'Sua ideia será enviada para análise interna.'
                  : 'Sua ideia será enviada para análise interna, Sua mensagem está criptografada e apenas o RH tem acesso.',
            ),
          ],
        ),
        colorTitle: AppColor.pantone348C,
        colorText: AppColor.neutral1,
        fontSizeTitle: 18,
        titleButton1: 'Agora não',
        textColorBtn1: AppColor.pantone348C,
        borderColorBtn1: AppColor.pantone348C,
        backgroundColorBtn1: Colors.transparent,
        onPressedBtn1: () {
          onCancel();
        },
        titleButton2: 'Confirmar',
        textColorBtn2: Colors.white,
        backgroundColorBtn2: AppColor.pantone348C,
        borderColorBtn2: AppColor.pantone348C,
        onPressedBtn2: () async {
          await validMessage();
        },
      );
    } else {
      await SnackbarAppComponent.show(
        Get.context!,
        text: 'Descreva sua ideia antes enviar',
      );
    }
  }

  validMessage() {
    EService e = EService();
    String text = editTextOpinionCtrl.text;

    if (isCheckAnonymous.value == true) {
      stepsLoading.value = 1;
      Future.delayed(const Duration(seconds: 3)).then((t) {
        String message = e.enc(text);
        sendOpinionUser(message);
      });
    } else {
      stepsLoading.value = 3;
      sendOpinionUser(text);
    }
  }

  sendOpinionUser(String message) async {
    FocusManager.instance.primaryFocus?.unfocus();
    Response res = await repo.postShareIdea(
      message: message,
      anonymous: isCheckAnonymous.value,
    );
    await AuthStatusCode.getStatus(
      res,
      (message) async {
        stepsLoading.value = 0;
        await resetData();
        await showAlertSuccessSend();
      },
      (error) async {
        stepsLoading.value = 0;
        await SnackbarAppComponent.show(Get.context!, text: error);
      },
    );
  }

  showAlertSuccessSend() async {
    await PopupAppComponent.show(
      Get.context!,
      titleText: 'Sugestão enviada com sucesso',
      contentText: 'Agradecemos por contribuir com sua ideia.',
      imageUrl: '',
      titleButton: 'Voltar para a home',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.pantone348C,
      fontSizeTitle: 18,
      onPressedConfirm: () {
        Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
      },
    );
  }

  resetData() {
    isCheckAnonymous.value = false;
    editTextOpinionCtrl.clear();
    counterTextEvent.value = 1000;
  }
}
