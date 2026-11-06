import 'package:get/get.dart';

import '../controller/share_app.controller.dart';

class ShareAppBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ShareAppController>(() => ShareAppController());
  }
}
