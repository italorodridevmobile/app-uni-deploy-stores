import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../data/models/collaborator/media.model.dart';
import '../../../../../data/repository/collaborator/library.repository.dart';
import '../../../../../data/utils/statuscode_validator.dart';
import '../../../../../services/player.services.dart';
import '../../../../utils/components/toolbars/filter_search.dart';
import '../../player/view/player.dart';
import '../enums/categories_movie.enum.dart';
import '../enums/type_midia_enum.dart';

class ListMoviesController extends GetxController {
  LibraryRepository repo = LibraryRepository();
  final PlayerService playerService = Get.find<PlayerService>();
  ValueNotifier<List<MediaModel>> listMovies = ValueNotifier([]);
  ValueNotifier<String> selectedCategory = ValueNotifier(
    CategoriesMovieEnum.all.toString(),
  );
  RxBool isLoading = false.obs;
  final List<FilterItem> categoriesVideo = [
    FilterItem(
      label: CategoriesMovieEnum.videoCast,
      value: CategoriesMovieEnum.videoCast,
    ),
    FilterItem(
      label: CategoriesMovieEnum.videos,
      value: CategoriesMovieEnum.videos,
    ),
    FilterItem(
      label: CategoriesMovieEnum.comunicados,
      value: CategoriesMovieEnum.comunicados,
    ),
  ];

  @override
  void onReady() async {
    await reload();
    super.onReady();
  }

  Future<void> reload() async {
    listMovies.value.clear();
    if (selectedCategory.value == CategoriesMovieEnum.all) {
      await getAllMovies();
    } else {
      await getMoviesCategory();
    }
  }

  Future<void> getAllMovies() async {
    try {
      setLoading(true);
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

  Future<void> getMoviesCategory() async {
    try {
      setLoading(true);
      final res = await repo.getMediasCategory(
        category: selectedCategory.value,
        type: TypeLibraryEnum.movie,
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

            listMovies.value = list;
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
