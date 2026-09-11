import 'package:app_colabora_unimedjp/app/modules/game/monthly-challenge/controller/monthly_challenge.controller.dart';
import 'package:get/get.dart';

class MonthlyChallengeBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MonthlyChallengeController>(() => MonthlyChallengeController());
  }
}
