import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../data/models/collaborator/media.model.dart';
import '../../../../../data/repository/collaborator/library.repository.dart';
import '../../../../../data/utils/statuscode_validator.dart';
import '../../../../../services/player.services.dart';
import '../../../../utils/components/toolbars/filter_search.dart';
import '../../player/view/player.dart';
import '../enums/categories_movie.enum.dart';
import '../enums/categories_music.enum.dart';
import '../enums/type_midia_enum.dart';

class ListMusicsController extends GetxController {
  LibraryRepository repo = LibraryRepository();
  final PlayerService playerService = Get.find<PlayerService>();
  ValueNotifier<List<MediaModel>> listMusics = ValueNotifier([]);
  ValueNotifier<String> selectedCategory = ValueNotifier(
    CategoriesMovieEnum.all.toString(),
  );
  RxBool isLoading = false.obs;
  final List<FilterItem> categoriesMusic = [
    FilterItem(
      label: CategoriesMusicEnum.podCast,
      value: CategoriesMusicEnum.podCast,
    ),
    FilterItem(
      label: CategoriesMusicEnum.outros,
      value: CategoriesMusicEnum.outros,
    ),
  ];

  @override
  void onReady() {
    reload();
    super.onReady();
  }

  Future<void> reload() async {
    listMusics.value.clear();
    if (selectedCategory.value == CategoriesMusicEnum.all) {
      await getAllMusics();
    } else {
      await getMusicsCategory();
    }
  }

  Future<void> getAllMusics() async {
    try {
      setLoading(true);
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
            setLoading(false);
          }
        },
        (error) async {
          setLoading(false);
          throw Exception(error);
        },
      );
    } catch (e) {
      setLoading(false);
      rethrow;
    }
  }

  Future<void> getMusicsCategory() async {
    try {
      setLoading(true);
      final res = await repo.getMediasCategory(
        category: selectedCategory.value,
        type: TypeLibraryEnum.music,
      );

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
            setLoading(false);
          }
        },
        (error) async {
          setLoading(false);
          throw Exception(error);
        },
      );
    } catch (e) {
      setLoading(false);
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

  setLoading(bool value) {
    isLoading.value = value;
  }
}
