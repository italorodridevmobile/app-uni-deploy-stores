import 'package:app_colabora_unimedjp/app/data/repository/collaborator/gallery_repository.dart';
import 'package:get/get.dart';

import '../../../../../data/models/collaborator/gallery.model.dart';
import '../../../../../services/authentication.service.dart';
import '../../../../../services/feed_notices.service.dart';
import '../../../../auth/login/enums/user_created_type.enum.dart';

class DetailGalleryController extends GetxController {
  GalleryRepository _galleryRepository = GalleryRepository();

  Rx<GalleryModel?> galleryFull = Rx(null);
  Rx<bool> isLoading = Rx(true);
  final Rx<String?> errorMessage = Rx(null);

  final idGallery = Get.arguments['idGallery'];

  @override
  void onReady() {
    super.onReady();
    loadGallery();
    addPointsWatchGallery();
  }

  addPointsWatchGallery() {
     AuthenticationService authService = Get.find<AuthenticationService>();
    if (authService.userSession.value?.userType.name == UserCreatedTypeEnum.COLABORADOR.name) {
      Get.find<FeedNoticeService>().addPointsWatchGallery(id: idGallery);
    }
    
  }

  Future<void> loadGallery() async {
    isLoading.value = true;

    try {
      final res = await _galleryRepository.getGalleryById(idGallery);

      galleryFull.value = GalleryModel.fromMap(res.body);

      errorMessage.value = null;
    } catch (e, s) {
      print(e);
      errorMessage.value =
          "Ocorreu um erro inesperado ao tentar carregar essa galeria";
    } finally {
      isLoading.value = false;
    }
  }
}
