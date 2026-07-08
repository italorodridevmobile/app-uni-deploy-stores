import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../../data/models/collaborator/gallery_resumed.model.dart';
import '../../../../../data/repository/collaborator/gallery_repository.dart';
import '../../../../../data/utils/statuscode_validator.dart';
import '../../../../../services/config.service.dart';

class ListGallerysController extends GetxController {

  final ConfigService configService = Get.find<ConfigService>();
  final GalleryRepository _galleryRepository = GalleryRepository();
  ScrollController scrollController = ScrollController();

  RxInt currentPage = 0.obs;
  int totalPages = 0;
  RxBool firstLoad = (false).obs;
  RxList<GalleryResumedModel> listGallery = <GalleryResumedModel>[].obs;

  @override
  void onReady() {
    detectEndReachInScroll();
    loadNextGalleryPhotos();
    super.onReady();
  }

  detectEndReachInScroll() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent &&
          !scrollController.position.outOfRange) {
        if (!configService.isLoading && currentPage.value < totalPages) {
          loadNextGalleryPhotos();
        }
      }
    });
  }

  Future<void> loadNextGalleryPhotos() async {

    try {
      final res = await _galleryRepository.getGallery(currentPage.value);

      AuthStatusCode.getStatus(
        res, 
        (message) {

          final list = (res.body['content'] as List)
                .map((i) => GalleryResumedModel.fromMap(i))
                .toList();

          listGallery.addAll(list);
          listGallery.refresh();
          totalPages = res.body['totalPages'];

          currentPage.value = currentPage.value + 1;
        },
        (error) {
        } 
      );
    } catch (e) {

    } finally {
      firstLoad.value = true;
    }
  }

}