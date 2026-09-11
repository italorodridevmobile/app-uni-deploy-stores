import 'package:app_colabora_unimedjp/app/modules/collaborator/library-module/detail-notice/controller/detail_notice.controller.dart';
import 'package:get/get.dart';

class DetailNoticeBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DetailNoticeController>(() => DetailNoticeController());
  }
}
