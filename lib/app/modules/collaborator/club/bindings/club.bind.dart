import 'package:get/get.dart';

import '../controller/club.controller.dart';

class ClubBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ClubController>(() => ClubController());
  }
}
