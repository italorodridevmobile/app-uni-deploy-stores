import 'package:get/get.dart';

import '../controller/faq.controller.dart';

class FaqBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FaqController>(() => FaqController());
  }
}
