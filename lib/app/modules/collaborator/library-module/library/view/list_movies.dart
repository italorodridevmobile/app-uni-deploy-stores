import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../data/models/collaborator/media.model.dart';
import '../../../../../services/config.service.dart';
import '../../../../utils/components/progress_app.component.dart';
import '../../../../utils/components/toolbars/filter_search.dart';
import '../../../../utils/components/toolbars/toolbar_app.component.dart';
import '../../player/view/player.dart';
import '../controller/list_movies.controller.dart';
import '../enums/categories_movie.enum.dart';
import 'components/card_movie.dart';

class ListMoviesPage extends GetView<ListMoviesController> {
  final ConfigService configService = Get.find<ConfigService>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            colorText: AppColor.pantone348C,
            onPressedMenu: () {},
            title: "Explore e aprenda",
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColor.primary,
          onRefresh: () async {
            await controller.getAllMovies();
          },
          child: Obx(() {
            return Column(
              children: [
                const SizedBox(height: 20),
                ValueListenableBuilder(
                  valueListenable: controller.selectedCategory,
                  builder: (context, selected, child) {
                    return FilterSearch(
                      listItems: [
                        FilterItem(
                          label: 'Ver todos',
                          value: CategoriesMovieEnum.all,
                        ),
                        ...controller.categoriesVideo,
                      ],
                      onPress: (category) {
                        controller.selectedCategory.value = category;
                        controller.reload();
                      },
                      selectedValue: selected,
                    );
                  },
                ),
                controller.isLoading.value
                    ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 200),
                        child: ProgressAppComponent(),
                      )
                    : Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 30,
                          ),
                          child: ValueListenableBuilder(
                            valueListenable: controller.listMovies,
                            builder: (context, List<MediaModel> list, child) {
                              if (list.isNotEmpty) {
                                return GridView.builder(
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        mainAxisSpacing: 20,
                                        crossAxisSpacing: 10,
                                        mainAxisExtent: 265,
                                      ),
                                  itemCount: list.length,
                                  itemBuilder: (context, index) {
                                    final data = list[index];
                                    return CardMovie(
                                      data: data,
                                      onPressed: (data) {
                                        toPlayer(context, controller, data);
                                      },
                                    );
                                  },
                                );
                              } else {
                                return const Center(
                                  child: Text("Nenhum vídeo encontrado."),
                                );
                              }
                            },
                          ),
                        ),
                      ),
              ],
            );
          }),
        ),
      ),
    );
  }

  toPlayer(BuildContext context, ctrl, MediaModel data) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PlayerPage(data: data)),
    );
  }
}
