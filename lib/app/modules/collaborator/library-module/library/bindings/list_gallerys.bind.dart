import 'package:app_colabora_unimedjp/app/modules/collaborator/library-module/library/controller/list_gallerys.controller.dart';
import 'package:get/get.dart';

class ListGallerysBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ListGallerysController>(() => ListGallerysController());
  }
}
