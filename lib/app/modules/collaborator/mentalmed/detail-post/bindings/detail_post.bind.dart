import 'package:get/get.dart';

import '../controller/detail.controller.dart';

class DetailPostBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DetailPostController>(() => DetailPostController());
  }
}
