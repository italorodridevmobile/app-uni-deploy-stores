import 'package:get/get.dart';

import '../controller/points.controller.dart';

class PointsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PointsController>(() => PointsController());
  }
}
