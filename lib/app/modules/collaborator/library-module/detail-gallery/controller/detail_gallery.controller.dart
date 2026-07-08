import 'package:app_colabora_unimedjp/app/data/repository/collaborator/gallery_repository.dart';
import 'package:get/get.dart';

import '../../../../../data/models/collaborator/gallery.model.dart';

class DetailGalleryController extends GetxController {
  GalleryRepository _galleryRepository = GalleryRepository();

  Rx<GalleryModel?> galleryFull = Rx(null);
  Rx<bool> isLoading = Rx(true);
  final Rx<String?> errorMessage = Rx(null);

  final idNotice = Get.arguments['idGallery'];

  @override
  void onReady() {
    super.onReady();
    loadGallery();
  }

  Future<void> loadGallery() async {

    isLoading.value = true;

    try {
      final res = await _galleryRepository.getGalleryById(idNotice);

      galleryFull.value = GalleryModel.fromMap(res.body);

      errorMessage.value = null;
    } catch (e, s) {
      print(e);
      errorMessage.value = "Ocorreu um erro inesperado ao tentar carregar essa galeria";
    } finally {
      isLoading.value = false;
    }
  }
}