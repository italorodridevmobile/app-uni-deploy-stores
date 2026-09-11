import 'package:app_colabora_unimedjp/app/services/authentication.service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../config/colors/colors.dart';
import '../../../../data/keys/shared_preferences.keys.dart';
import '../../../../routers/app_routers.dart';
import '../../../../services/checkin.services.dart';
import '../../../../services/config.service.dart';
import '../../../auth/login/enums/user_created_type.enum.dart';
import '../../../utils/components/alerts/popup_app.component.dart';
import '../../../utils/components/alerts/popup_double_app.component.dart';

class TabsHomeCollaboratorController extends GetxController {
  final AuthenticationService auth = Get.find<AuthenticationService>();
  final ConfigService configService = Get.find<ConfigService>();
  final CheckInsService checkInService = Get.find<CheckInsService>();

  final RxBool stopHomeAnimations = false.obs;

  @override
  void onInit() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (auth.userSession.value?.userType == UserCreatedTypeEnum.COLABORADOR) {
        validAlertCheckIn();
      }
    });

    Future.delayed(const Duration(seconds: 2), () {
      stopHomeAnimations.value = true;
    });
    checkForUpdate();
    super.onInit();
  }

  Future<void> checkForUpdate() async {
    if (kDebugMode) return;

    try {
      final AppUpdateInfo info = await InAppUpdate.checkForUpdate();

      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        await InAppUpdate.performImmediateUpdate();
      }
    } catch (e) {
      print("Erro ao verificar atualização: $e");
    }
  }

  showAlertUpdateDadaUser(BuildContext context) async {
    await PopupDoubleAppComponent.show(
      context,
      imageUrl: '',
      titleText: 'Atualize seus dados',
      contentText:
          'Manter seu cadastro em dia ajuda a personalizar sua experiência no Colabora Unimed. É rapidinho',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.neutral1,
      fontSizeTitle: 18,
      titleButton1: 'Depois',
      textColorBtn1: AppColor.pantone348C,
      borderColorBtn1: AppColor.pantone348C,
      backgroundColorBtn1: Colors.transparent,
      onPressedBtn1: () {},
      titleButton2: 'Atualizar agora',
      textColorBtn2: Colors.white,
      backgroundColorBtn2: AppColor.pantone348C,
      borderColorBtn2: AppColor.pantone348C,
      onPressedBtn2: () {},
    );
  }

  validAlertCheckIn() async {
    await checkInService.getAllCheckInsDay(
      onSuccess: (checkIns) {
        if (checkIns.isEmpty) {
          showAlertCheckIn();
        }
      },
      onError: () {},
    );
  }

  showAlertCheckIn() async {
    await PopupDoubleAppComponent.show(
      Get.context!,
      isWidgetDescription: true,
      imageUrl: '',
      titleText: 'Como você está hoje?',
      contentText: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          TextComponent(
            textAlign: TextAlign.center,
            value:
                'Faça seu check-in de saúde e acompanhe seu bem-estar \n todos os dias.',
          ),
          const SizedBox(height: 4), // Espaçamento entre as linhas
          TextComponent(
            value: 'Leva menos de 1 minuto.',
            textAlign: TextAlign.center,
            fontWeight: FontWeight.w600,
            color: AppColor.mediumSecondary,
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
        validShowPopupTermsCheckIn();
      },
      titleButton2: 'Fazer check-in',
      textColorBtn2: Colors.white,
      backgroundColorBtn2: AppColor.pantone348C,
      borderColorBtn2: AppColor.pantone348C,
      onPressedBtn2: () {
        validShowPopupTermsCheckIn();
        Get.toNamed(RoutesApp.CHECKIN);
      },
    );
  }

  validShowPopupTermsCheckIn() async {
    SharedPreferences sp = await SharedPreferences.getInstance();
    bool isVisibleTermsCheckIn = sp.getBool(TERMS_CHECKIN_KEY) ?? false;

    if (isVisibleTermsCheckIn == false) {
      showPopupTermsCheckIn();
      sp.setBool(TERMS_CHECKIN_KEY, true);
    }
  }

  void showPopupTermsCheckIn() async {
    await PopupAppComponent.show(
      Get.context!,
      titleText: 'Como tratamos seus dados',
      contentText: """
    O Colabora não compartilha dados de saúde com gestores, coordenação ou RH.\n
    Seu objetivo é promover comunicação, engajamento, aprendizado e bem-estar.\n
    Não há pré-diagnóstico. Qualquer avaliação é feita exclusivamente por psicólogo, apenas se o colaborador desejar.\n
    Todas as informações são tratadas com sigilo, segurança e boas práticas de proteção de dados.\n
    O Colabora não influencia promoções, advertências ou desligamentos.
    """,
      titleButton: 'Estou ciente',
      onPressedConfirm: () {},
    );
  }
}
