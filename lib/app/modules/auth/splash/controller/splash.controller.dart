import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  ConfigService configService = Get.find<ConfigService>();

  initCountSplash() {
    Future.delayed(const Duration(seconds: 3), () async {
      bool permissionsAccepted = await configService.hasAcceptedAndGrantedPermissions();
      if(permissionsAccepted) {
        Get.toNamed(RoutesApp.LOGIN);
      } else {
        Get.toNamed(RoutesApp.PERMISSOES);
      }
    });
  }
}
