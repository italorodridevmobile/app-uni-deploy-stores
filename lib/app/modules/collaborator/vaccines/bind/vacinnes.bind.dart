import 'package:get/get.dart';

import '../controller/vacinnes.controller.dart';

class VaccinesBinding implements Bindings {
  @override
  void dependencies() {
    Get.put<VacinnesController>(VacinnesController());
  }
}
