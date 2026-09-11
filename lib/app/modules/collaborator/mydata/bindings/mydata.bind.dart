import 'package:get/get.dart';

import '../controller/mydata.controller.dart';

class MyDataBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MyDataController>(() => MyDataController());
  }
}
