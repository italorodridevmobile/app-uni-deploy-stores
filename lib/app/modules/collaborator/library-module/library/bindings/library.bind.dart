import 'package:app_colabora_unimedjp/app/modules/collaborator/library-module/library/controller/library.controller.dart';
import 'package:get/get.dart';

class LibraryBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LibraryController>(() => LibraryController());
  }
}
