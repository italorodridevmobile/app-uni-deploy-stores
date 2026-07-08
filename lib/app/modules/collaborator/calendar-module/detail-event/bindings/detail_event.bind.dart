import 'package:get/get.dart';

import '../controller/detail_event.controller.dart';

class DetailEventBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DetailEventController>(() => DetailEventController());
  }
}
