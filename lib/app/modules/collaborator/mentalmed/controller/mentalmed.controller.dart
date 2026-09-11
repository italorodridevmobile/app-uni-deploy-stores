import 'dart:async';

import 'package:app_colabora_unimedjp/app/services/mentalmed.service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/models/collaborator/media.model.dart';
import '../../../../data/repository/collaborator/library.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../library-module/library/enums/categories_posts.enum.dart';
import '../../library-module/library/enums/type_midia_enum.dart';

class MentalMedController extends GetxController {
  MentalMedService mentalMedService = Get.find<MentalMedService>();
  PageController pageSlideCtrl = PageController();
  LibraryRepository repo = LibraryRepository();
  ValueNotifier<List<MediaModel>> listGalleryPhotos = ValueNotifier([]);
  RxBool isLoading = false.obs;
  late final PageController pageController;
  int _currentPage = 0;

  @override
  void onInit() {
    pageController = PageController();
    _startAutoPlay();
    super.onInit();
  }

  @override
  void onReady() async {
    await mentalMedService.clearSavedContact();
    await mentalMedService.showPopupSelectContact();
    await setPeriodicSlide();
    await getPhotos();
    super.onReady();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void _startAutoPlay() {
    Future.delayed(const Duration(seconds: 5), () {
      _currentPage++;

      if (_currentPage >= listGalleryPhotos.value.length) {
        _currentPage = 0;
      }

      pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );

      _startAutoPlay(); // loop infinito
    });
  }

  setPeriodicSlide() {
    Timer.periodic(const Duration(seconds: 10), (timer) async {
      if (pageSlideCtrl.hasClients) {
        await pageSlideCtrl.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeIn,
        );
      }
    });
  }

  Future<void> getPhotos() async {
    isLoading.value = true;
    try {
      final res = await repo.getMediasCategory(
        category: CategoriesPostsEnum.eventosMentalmed,
        type: TypeLibraryEnum.post,
      );

      await AuthStatusCode.getStatus(
        res,
        (message) {
          if (res.body != null) {
            listGalleryPhotos.value = (res.body as List)
                .map((i) => MediaModel.fromJson(i))
                .toList();
            isLoading.value = false;
          }
        },
        (error) async {
          isLoading.value = false;
          throw Exception(error);
        },
      );
    } catch (e) {
      isLoading.value = false;
      rethrow;
    }
  }
}
