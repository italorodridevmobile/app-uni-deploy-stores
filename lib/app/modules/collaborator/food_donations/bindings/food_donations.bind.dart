import 'package:get/get.dart';

import '../controller/donate.controller.dart';
import '../controller/food_donations.controller.dart';

class FoodDonationsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FoodDonationsController>(() => FoodDonationsController());
  }
}

class DonateBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DonateController>(() => DonateController());
  }
}
