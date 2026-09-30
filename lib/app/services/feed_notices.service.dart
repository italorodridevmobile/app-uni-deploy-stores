import 'package:app_colabora_unimedjp/app/data/repository/collaborator/gallery_repository.dart';
import 'package:app_colabora_unimedjp/app/data/repository/collaborator/notice_repository.dart';
import 'package:app_colabora_unimedjp/app/services/coins.service.dart';
import 'package:get/get.dart';

import '../modules/utils/components/alerts/popup_app.component.dart';

class FeedNoticeService extends GetxService {
  GalleryRepository repoGallery = GalleryRepository();
  NoticeRepository repoNotice = NoticeRepository();

  Future<FeedNoticeService> init() async {
    return this;
  }

  Future<void> addPointsWatchNotices({required int id}) async {
    Response res = await repoNotice.postWatchNotice(id: id);
    if (res.statusCode == 204) {
      await PopupAppComponent.show(
        Get.context!,
        titleText: 'Você acaba de ganhar 10 pontos!',
        contentText:
            'Continue acompanhando as novidades da Unimed JP e fique por dentro das nossas iniciativas. A sua participação faz a diferença!',
        titleButton: 'Continuar',
        onPressedConfirm: () {
          Get.find<CoinsService>().loadCoins();
        },
      );
    } else if (res.statusCode == 409) {
      print('Você já recebeu pontos por acessar esse conteúdo.');
    }
  }

  Future<void> addPointsWatchGallery({required int id}) async {
    Response res = await repoGallery.postWatchGallery(id: id);
    if (res.statusCode == 204) {
      await PopupAppComponent.show(
        Get.context!,
        titleText: 'Você acaba de ganhar 10 pontos!',
        contentText:
            'Continue acompanhando as novidades da Unimed JP e fique por dentro das nossas iniciativas. A sua participação faz a diferença!',
        titleButton: 'Continuar',
        onPressedConfirm: () {
          Get.find<CoinsService>().loadCoins();
        },
      );
    } else if (res.statusCode == 409) {
      print('Você já recebeu pontos por acessar esse conteúdo.');
    }
  }
}
