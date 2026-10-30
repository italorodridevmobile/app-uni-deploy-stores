import 'package:get/get.dart';

import '../controller/web_view.controller.dart';

class WebViewBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WebViewController>(() => WebViewController());
  }
}
