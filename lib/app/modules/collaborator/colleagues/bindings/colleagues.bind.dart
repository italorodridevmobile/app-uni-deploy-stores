import 'package:get/get.dart';

import '../controller/colleagues_search.controller.dart';

class ColleaguesSearchBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ColleaguesSearchController>(() => ColleaguesSearchController());
  }
}

