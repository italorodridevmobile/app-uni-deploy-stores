import 'package:get/get.dart';

import '../controller/mentalmed.controller.dart';

class MentalMedBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MentalMedController>(() => MentalMedController());
  }
}
