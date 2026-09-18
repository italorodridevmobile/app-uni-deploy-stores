import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  ConfigService configService = Get.find<ConfigService>();

  bool _splashStarted = false;

  @override
  void onReady() {
    super.onReady();
    initCountSplash();
  }

  initCountSplash() {
    if (_splashStarted) return;
    _splashStarted = true;

    Future.delayed(const Duration(seconds: 3), () async {
      try {
        bool permissionsAccepted =
            await configService.hasAcceptedAndGrantedPermissions();
        if (permissionsAccepted) {
          Get.offNamed(RoutesApp.LOGIN);
        } else {
          Get.offNamed(RoutesApp.PERMISSOES);
        }
      } catch (e, s) {
        // Nunca deixar o usuário preso na splash: se a checagem de
        // permissões falhar por qualquer motivo, segue para o login.
        Get.log('SplashController.initCountSplash failed: $e\n$s', isError: true);
        Get.offNamed(RoutesApp.LOGIN);
      }
    });
  }
}
