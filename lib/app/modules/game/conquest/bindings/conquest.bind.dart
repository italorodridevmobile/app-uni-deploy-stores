import 'package:get/get.dart';

import '../controller/conquest.controller.dart';

class ConquestBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConquestController>(() => ConquestController());
  }
}
