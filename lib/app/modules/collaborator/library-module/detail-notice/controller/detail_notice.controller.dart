import 'package:app_colabora_unimedjp/app/data/repository/collaborator/notice_repository.dart';
import 'package:app_colabora_unimedjp/app/modules/auth/login/enums/user_created_type.enum.dart';
import 'package:app_colabora_unimedjp/app/services/authentication.service.dart';
import 'package:app_colabora_unimedjp/app/services/feed_notices.service.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../../data/models/collaborator/notice.model.dart';

class DetailNoticeController extends GetxController {
  final NoticeRepository _noticeRepository = NoticeRepository();
  final ScrollController scrollController = ScrollController();
  bool _pointsAdded = false;

  Rx<NoticeModel?> noticeFull = Rx(null);
  Rx<bool> isLoading = Rx(true);
  final Rx<String?> errorMessage = Rx(null);
  final idNotice = Get.arguments['idNotice'];

  @override
  void onReady() {
    super.onReady();
    loadNotice();
    onChangeScrollBottom();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  onChangeScrollBottom() {
    scrollController.addListener(_checkReachedBottom);
  }

  // Também é chamado após o carregamento: se o conteúdo couber na tela,
  // não há scroll (maxScrollExtent == 0) e o listener nunca dispara.
  void _checkReachedBottom() {
    if (_pointsAdded || !scrollController.hasClients) return;
    final position = scrollController.position;
    if (position.pixels >= position.maxScrollExtent) {
      _pointsAdded = true;
      addPointsWatchNotices();
    }
  }

  addPointsWatchNotices() {
    AuthenticationService authService = Get.find<AuthenticationService>();
    if (authService.userSession.value?.userType.name ==
        UserCreatedTypeEnum.COLABORADOR.name) {
      Get.find<FeedNoticeService>().addPointsWatchNotices(id: idNotice);
    }
  }

  Future<void> loadNotice() async {
    isLoading.value = true;

    try {
      final res = await _noticeRepository.getNoticeById(idNotice);

      noticeFull.value = NoticeModel.fromMap(res.body);

      errorMessage.value = null;
    } catch (e, s) {
      errorMessage.value =
          "Ocorreu um erro inesperado ao tentar carregar essa notícia";
    } finally {
      isLoading.value = false;
    }

    if (errorMessage.value == null) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _checkReachedBottom());
    }
  }
}
