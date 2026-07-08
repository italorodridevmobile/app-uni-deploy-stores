import 'package:app_colabora_unimedjp/app/data/repository/collaborator/notice_repository.dart';
import 'package:get/get.dart';

import '../../../../../data/models/collaborator/notice.model.dart';

class DetailNoticeController extends GetxController {

  NoticeRepository _noticeRepository = NoticeRepository();

  Rx<NoticeModel?> noticeFull = Rx(null);
  Rx<bool> isLoading = Rx(true);
  final Rx<String?> errorMessage = Rx(null);

  final idNotice = Get.arguments['idNotice'];

  @override
  void onReady() {
    super.onReady();
    loadNotice();

  }

  Future<void> loadNotice() async {

    isLoading.value = true;

    try {
      final res = await _noticeRepository.getNoticeById(idNotice);

      noticeFull.value = NoticeModel.fromMap(res.body);

      errorMessage.value = null;
    } catch (e, s) {
      errorMessage.value = "Ocorreu um erro inesperado ao tentar carregar essa notícia";
    } finally {
      isLoading.value = false;
    }
  }
}
