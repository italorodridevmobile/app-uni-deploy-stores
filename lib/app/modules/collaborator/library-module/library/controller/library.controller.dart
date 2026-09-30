import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../data/models/collaborator/gallery_resumed.model.dart';
import '../../../../../data/models/collaborator/media.model.dart';
import '../../../../../data/models/collaborator/notice_resumed.model.dart';
import '../../../../../data/repository/collaborator/gallery_repository.dart';
import '../../../../../data/repository/collaborator/library.repository.dart';
import '../../../../../data/repository/collaborator/notice_repository.dart';
import '../../../../../data/utils/statuscode_validator.dart';
import '../../../../../services/player.services.dart';
import '../../player/view/player.dart';
import '../enums/type_midia_enum.dart';

class LibraryController extends GetxController {
  final PlayerService playerService = Get.find<PlayerService>();
  LibraryRepository repo = LibraryRepository();
  GalleryRepository galleryRepository = GalleryRepository();
  NoticeRepository noticeRepository = NoticeRepository();
  ValueNotifier<List<NoticeResumedModel>> listNotices = ValueNotifier([]);
  ValueNotifier<List<MediaModel>> listMovies = ValueNotifier([]);
  ValueNotifier<List<MediaModel>> listMusics = ValueNotifier([]);
  ValueNotifier<List<MediaModel>> listHighlightsOfTheMonth = ValueNotifier([]);
  ValueNotifier<List<GalleryResumedModel>> listGalleryPhotos = ValueNotifier([]);
  RxBool isLoading = false.obs;
  late final PageController pageController;
  Timer? _autoPlayTimer;

  int currentPageNews = 1;
  int totalPagesNews = 0;
  int totalElementsNews = 0;

  @override
  void onInit() {
    pageController = PageController();
    _startAutoPlay();
    loadData();
    super.onInit();
  }

  @override
  void onClose() {
    _autoPlayTimer?.cancel();
    pageController.dispose();
    super.onClose();
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!pageController.hasClients || listGalleryPhotos.value.length <= 1) {
        return;
      }

      // Avança de forma relativa: o carrossel é infinito e trata o
      // "wrap-around" da última para a primeira imagem sozinho.
      pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> loadData() async {
    try {
      isLoading.value = true;

      await Future.wait([
        getNotices(),
        getMusics(),
        getMovies(),
        getPhotos(),
      ]);
    } catch (e) {
      print(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getNotices() async {
    try {
      final res = await noticeRepository.getNoticeHome();
      
      await AuthStatusCode.getStatus(
        res,
        (message) {
          final list = (res.body as List)
                .map((i) => NoticeResumedModel.fromMap(i))
                .toList();
          
          listNotices.value = list;
        },
        (error) async {
          throw Exception(error);
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> getMusics() async {
    try {
      final res = await repo.getAllMedias(type: TypeLibraryEnum.music);

      await AuthStatusCode.getStatus(
        res,
        (message) {
          if (res.body != null) {
            final list = (res.body as List)
                .map((i) => MediaModel.fromJson(i))
                .toList();

            list.sort((a, b) {
              if (a.isLive == b.isLive) return 0;
              return a.isLive! ? -1 : 1;
            });

            listMusics.value = list;
            playerService.playListMusic.value = list;
          }
        },
        (error) async {
          throw Exception(error);
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> getMovies() async {
    try {
      final res = await repo.getAllMedias(type: TypeLibraryEnum.movie);

      await AuthStatusCode.getStatus(
        res,
        (message) {
          if (res.body != null) {
            final list = (res.body as List)
                .map((i) => MediaModel.fromJson(i))
                .toList();

            list.sort((a, b) {
              if (a.isLive == b.isLive) return 0;
              return a.isLive! ? -1 : 1;
            });

            listMovies.value = list;
            playerService.playListMovies.value = list;
          }
        },
        (error) async {
          throw Exception(error);
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> getPhotos() async {
    try {
      final res = await galleryRepository.getGalleryHome();

      await AuthStatusCode.getStatus(
        res,
        (message) {
          final list = (res.body as List)
                .map((i) => GalleryResumedModel.fromMap(i))
                .toList();
          
          listGalleryPhotos.value = list;
        },
        (error) async {
          throw Exception(error);
        },
      );
    } catch (e) {
      print(e);
      rethrow;
    }
  }

  toPlayer(BuildContext context, MediaModel data) {
    playerService.currentMedia.value = data;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PlayerPage(data: data)),
    );
  }
}
