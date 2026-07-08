import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../services/authentication.service.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/alerts/popup_double_app.component.dart';

class MenuOptionsController extends GetxController {
  late BuildContext context;
  final ConfigService configService = Get.find<ConfigService>();

  final AuthenticationService authenticationService =
      Get.find<AuthenticationService>();

  showAlertSignOut() {
    PopupDoubleAppComponent.show(
      context,
      imageUrl: '',
      titleText: 'Sair',
      contentText:
          'Tem certeza que deseja sair do app? \n Para entrar novamente, \n basta fazer o seu login.',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.neutral1,
      fontSizeTitle: 18,
      titleButton1: 'Não',
      textColorBtn1: AppColor.pantone348C,
      borderColorBtn1: AppColor.pantone348C,
      backgroundColorBtn1: Colors.transparent,
      onPressedBtn1: () {},
      titleButton2: 'Sim',
      textColorBtn2: Colors.white,
      backgroundColorBtn2: AppColor.pantone348C,
      borderColorBtn2: AppColor.pantone348C,
      onPressedBtn2: () {
        authenticationService.logout();
      },
    );
  }
}
