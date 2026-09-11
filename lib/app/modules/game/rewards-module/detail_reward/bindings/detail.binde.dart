import 'package:get/get.dart';

import '../controller/detail_reward.controller.dart';

class DetailRewardBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DetailRewardController>(() => DetailRewardController());
  }
}
