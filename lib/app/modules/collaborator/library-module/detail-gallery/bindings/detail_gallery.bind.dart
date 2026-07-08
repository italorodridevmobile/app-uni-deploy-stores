import 'package:app_colabora_unimedjp/app/modules/collaborator/library-module/detail-gallery/controller/detail_gallery.controller.dart';
import 'package:get/get.dart';

class DetailGalleryBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DetailGalleryController>(() => DetailGalleryController());
  }
}
