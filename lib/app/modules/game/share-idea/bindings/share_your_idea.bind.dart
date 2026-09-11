import 'package:get/get.dart';

import '../controller/share_idea.controller.dart';

class ShareIdeaBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ShareIdeaController>(() => ShareIdeaController());
  }
}
