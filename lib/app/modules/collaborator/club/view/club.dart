import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../data/models/collaborator/item_club.model.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/filter_search.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/club.controller.dart';
import 'components/card_enterprise_club.dart';
import 'components/card_item_club.dart';
import 'components/detail_item_club.dart';

class ClubPage extends GetView<ClubController> {
  final ConfigService configService = Get.find<ConfigService>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return LoadingOverlay(
        color: Colors.black.withAlpha(40),
        isLoading: configService.isLoading,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          appBar: AppBar(
            bottom: PreferredSize(
              preferredSize: const Size(double.infinity, 0),
              child: ToolbarAppComponent(
                onPressedMenu: () {},
                title: "Meu Uni Clube",
              ),
            ),
          ),
          body: SafeArea(
            child: Obx(() {
              return Column(
                children: [
                  Image.asset('assets/images/club_banner.jpg'),
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: TextAppComponent(
                      value:
                          'A Unimed JP oferece para você e sua família benefícios exclusivos em estabelecimentos parceiros nos mais diversos segmentos.',
                      color: AppColor.neutral1,
                    ),
                  ),
                  SizedBox(height: 8),
                  ValueListenableBuilder(
                    valueListenable: controller.listEnterprises,
                    builder: (context, enterprises, child) {
                      return SizedBox(
                        height: 80,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: enterprises.length,
                          itemBuilder: (context, index) {
                            final data = enterprises[index];
                            return CardEnterpriseClub(
                              data: data,
                              onPressed: () {
                                showDetail(context, data);
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  ValueListenableBuilder(
                    valueListenable: controller.selectedCategory,
                    builder: (context, selected, child) {
                      return ValueListenableBuilder(
                        valueListenable: controller.categoriesFilter,
                        builder: (context, categories, child) {
                          return FilterSearch(
                            listItems: [
                              FilterItem(label: 'Todos', value: 'all'),
                              ...categories,
                            ],
                            onPress: (category) {
                              controller.selectedCategory.value = category;
                              controller.filterByCategory();
                            },
                            selectedValue: selected,
                          );
                        },
                      );
                    },
                  ),
                  SizedBox(height: 20),
                  Divider(height: 0, color: AppColor.neutral2),
                  controller.isLoading.value
                      ? Padding(
                          padding: EdgeInsets.symmetric(vertical: 200),
                          child: ProgressAppComponent(),
                        )
                      : Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: ValueListenableBuilder(
                              valueListenable: controller.listEnterprises,
                              builder:
                                  (
                                    context,
                                    List<EnterpriseClubModel> list,
                                    child,
                                  ) {
                                    if (list.isNotEmpty) {
                                      return ListView.builder(
                                        itemCount: list.length,
                                        itemBuilder: (context, index) {
                                          final data = list[index];
                                          return CardItemClub(
                                            data: data,
                                            onPressed: () {
                                              showDetail(context, data);
                                            },
                                          );
                                        },
                                      );
                                    } else {
                                      return const Center(
                                        child: Text("Nenhum encontrado."),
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
    });
  }

  void showDetail(BuildContext context, EnterpriseClubModel data) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailItemClub(data: data)),
    );
  }
}
