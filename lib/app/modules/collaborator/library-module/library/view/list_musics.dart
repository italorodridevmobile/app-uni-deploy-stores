import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../data/models/collaborator/media.model.dart';
import '../../../../../services/config.service.dart';
import '../../../../utils/components/progress_app.component.dart';
import '../../../../utils/components/toolbars/filter_search.dart';
import '../../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/list_musics.controller.dart';
import '../enums/categories_movie.enum.dart';
import 'components/card_music.dart';

class ListMusicsPage extends GetView<ListMusicsController> {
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
            await controller.reload();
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
                        ...controller.categoriesMusic,
                      ],
                      onPress: (category) {
                        controller.selectedCategory.value = category;
                        controller.reload();
                      },
                      selectedValue: selected,
                    );
                  },
                ),
                const SizedBox(height: 16),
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
                            valueListenable: controller.listMusics,
                            builder: (context, List<MediaModel> list, child) {
                              if (list.isNotEmpty) {
                                return GridView.builder(
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        mainAxisSpacing: 20,
                                        crossAxisSpacing: 10,
                                        mainAxisExtent: 147,
                                      ),
                                  itemCount: list.length,
                                  itemBuilder: (context, index) {
                                    MediaModel data = list[index];
                                    return CardMusic(
                                      data: data,
                                      onPressed: () {
                                        controller.toPlayer(context, data);
                                      },
                                    );
                                  },
                                );
                              } else {
                                return const Center(
                                  child: Text("Nenhuma música encontrada."),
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
}
