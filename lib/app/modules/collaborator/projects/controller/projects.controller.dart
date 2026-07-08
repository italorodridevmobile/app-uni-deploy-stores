import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/models/collaborator/media.model.dart';
import '../../../../data/repository/collaborator/library.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../library-module/library/enums/categories_movie.enum.dart';
import '../../library-module/library/enums/categories_posts.enum.dart';
import '../../library-module/library/enums/type_midia_enum.dart';

class ProjectsController extends GetxController {
  LibraryRepository repo = LibraryRepository();
  ValueNotifier<List<MediaModel>> listProjects = ValueNotifier([]);
  ValueNotifier<String> selectedCategory = ValueNotifier(
    CategoriesMovieEnum.all.toString(),
  );
  RxBool isLoading = false.obs;

  @override
  void onReady() async {
    await getProjects();
    super.onReady();
  }

  Future<void> getProjects() async {
    try {
      setLoading(true);
      final res = await repo.getMediasCategory(
        category: CategoriesPostsEnum.projetos,
        type: TypeLibraryEnum.post,
      );

      await AuthStatusCode.getStatus(
        res,
        (message) {
          if (res.body != null) {
            final list = (res.body as List)
                .map((i) => MediaModel.fromJson(i))
                .toList();

            listProjects.value = list;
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

  setLoading(bool value) {
    isLoading.value = value;
  }
}
