import 'package:get/get.dart';

import '../controller/splash.controller.dart';

class SplashBinding implements Bindings {
  @override
  void dependencies() {
    // Get.put (não lazyPut): a splash precisa iniciar seu temporizador de
    // navegação mesmo que a view nunca referencie `controller` diretamente.
    Get.put<SplashController>(SplashController());
  }
}
