import 'package:get/get.dart';

import '../controller/player.controller.dart';

class PlayerBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlayerController>(() => PlayerController());
  }
}
