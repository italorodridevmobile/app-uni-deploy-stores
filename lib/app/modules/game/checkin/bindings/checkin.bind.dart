import 'package:get/get.dart';

import '../controller/checkin.controller.dart';

class CheckInBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CheckInController>(() => CheckInController());
  }
}
