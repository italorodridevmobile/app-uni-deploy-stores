import 'package:get/get.dart';

import '../controller/rewards.controller.dart';

class RewardsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RewardsController>(() => RewardsController());
  }
}
