import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/inputs/input_suggestions.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/switch_app.component.dart';
import '../../../utils/components/tab_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/ranking.controller.dart';
import 'components/card_ranking_individual.dart';
import 'components/card_ranking_setorial.dart';
import 'components/collaborator_points.sheet.dart';

class RankingPage extends GetView<RankingController> {
  final ConfigService configService = Get.find<ConfigService>();

  RankingPage({super.key});
  ValueNotifier<bool> isVisibleLevelEvent = ValueNotifier(false);

  Widget renderIndividualSection() {
    if (controller.showList.value) {
      return Expanded(
        child: Column(
          children: [
            Obx(() {
              if (controller.errorMessageLoadSectors.value != null) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Ocorreu um erro ao carregar os setores",
                        style: TextStyle(
                          color: AppColor.textColor,
                          fontSize: 12,
                          fontFamily: AppFont.UnimedSans,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: 160,
                        height: 30,
                        child: ButtonAppComponent(
                          padding: const EdgeInsets.all(0),
                          label: "Tentar novamente",
                          onPressed: () {
                            controller.loadSectors();
                          },
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (controller.loadingSectorsList.value ||
                  controller.listSetors.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Carregando setores",
                        style: TextStyle(
                          color: AppColor.textColor,
                          fontSize: 12,
                          fontFamily: AppFont.UnimedSans,
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: AppColor.highlight9,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return InputSuggestionsComponent(
                hintText: "Filtre pelo setor...",
                selectedItem: controller.selectedFilterSector,
                items: controller.listSetors,
                onChanged: (elem) {
                  controller.selectedFilterSector(elem);
                },
              );
            }),
            if (controller.errorMessageLoadColaborators.value != null)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: ErrorScreen(
                    title: controller.errorMessageLoadColaborators.value!,
                    tryAgainFunction: () {
                      controller.loadRankingCollaborators();
                    },
                  ),
                ),
              )
            else
              Expanded(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextAppComponent(
                          value: "Visualizar por: ",
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColor.pantone7722C,
                          fontFamily: AppFont.UnimedSans,
                        ),
                        SizedBox(
                          width: 150,
                          child: Row(
                            children: [
                              TextAppComponent(
                                value: "Pontos",
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColor.pantone7722C,
                                fontFamily: AppFont.UnimedSans,
                              ),
                              SizedBox(width: 8),
                              ValueListenableBuilder(
                                valueListenable: isVisibleLevelEvent,
                                builder: (context, isVisibleLevel, child) {
                                  return SwitchAppComponent(
                                    initialValue: isVisibleLevel,
                                    color: AppColor.pantone348C,
                                    onChanged: (change) {
                                      isVisibleLevelEvent.value =
                                          !isVisibleLevelEvent.value;
                                    },
                                  );
                                },
                              ),
                              SizedBox(width: 8),
                              TextAppComponent(
                                value: "Nível",
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColor.pantone7722C,
                                fontFamily: AppFont.UnimedSans,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextAppComponent(
                      value:
                          'Sua pontuação e seu histórico de pontos ficam visíveis para os demais colaboradores por transparência.',
                      fontSize: 12,
                      color: AppColor.neutral1,
                      fontFamily: AppFont.UnimedSans,
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: RefreshIndicator(
                        color: AppColor.primary,
                        onRefresh: () async {
                          await controller.loadRankingCollaborators();
                        },
                        child: NotificationListener<ScrollNotification>(
                          onNotification: (scrollInfo) {
                            if (scrollInfo.metrics.axis == Axis.vertical &&
                                scrollInfo.metrics.pixels >=
                                    scrollInfo.metrics.maxScrollExtent - 200) {
                              controller.loadMoreRankingCollaborators();
                            }
                            return false;
                          },
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount:
                                controller.rankingIndividual.length +
                                (controller.loadingMoreIndividual.value
                                    ? 1
                                    : 0),
                            itemBuilder: (context, index) {
                              if (index >=
                                  controller.rankingIndividual.length) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: AppColor.primary,
                                    ),
                                  ),
                                );
                              }

                              var positionEntity =
                                  controller.rankingIndividual[index];

                              return Column(
                                children: [
                                  AnimatedBuilder(
                                    animation: controller.animation,
                                    builder: (context, child) {
                                      return Opacity(
                                        opacity: controller
                                            .computeTimeAnimation(
                                              index,
                                              controller.animation.value,
                                            ),
                                        child: child,
                                      );
                                    },
                                    child: ValueListenableBuilder(
                                      valueListenable: isVisibleLevelEvent,
                                      builder: (context, isVisibleLevel, child) {
                                        return InkWell(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          onTap: positionEntity.userId == null
                                              ? null
                                              : () =>
                                                    CollaboratorPointsSheet.show(
                                                      context,
                                                      collaborator:
                                                          positionEntity,
                                                    ),
                                          child: CardRankingIndividual(
                                            position: positionEntity.position,
                                            score: positionEntity.score,
                                            name: positionEntity.name,
                                            sector: positionEntity.sector,
                                            photo: positionEntity.photo,
                                            isVisibleLevel: isVisibleLevel,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 13),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }

    return Container();
  }

  Widget renderSectoralScreen() {
    if (controller.showList.value) {
      if (controller.errorMessageLoadRankingSectors.value != null) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: ErrorScreen(
              title: controller.errorMessageLoadRankingSectors.value!,
              tryAgainFunction: () {
                controller.loadRankingSectors();
              },
            ),
          ),
        );
      } else {
        return Expanded(
          child: Column(
            children: [
              const SizedBox(height: 20),
              Expanded(
                child: RefreshIndicator(
                  color: AppColor.primary,
                  onRefresh: () async {
                    await controller.loadRankingSectors();
                  },
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (scrollInfo) {
                      if (scrollInfo.metrics.axis == Axis.vertical &&
                          scrollInfo.metrics.pixels >=
                              scrollInfo.metrics.maxScrollExtent - 200) {
                        controller.loadMoreRankingSectors();
                      }
                      return false;
                    },
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount:
                          controller.rankingSector.length +
                          (controller.loadingMoreSectors.value ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= controller.rankingSector.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColor.primary,
                              ),
                            ),
                          );
                        }

                        var positionEntity = controller.rankingSector[index];

                        return Column(
                          children: [
                            AnimatedBuilder(
                              animation: controller.animation,
                              builder: (context, child) {
                                return Opacity(
                                  opacity: controller.computeTimeAnimation(
                                    index,
                                    controller.animation.value,
                                  ),
                                  child: child,
                                );
                              },
                              child: ValueListenableBuilder(
                                valueListenable: isVisibleLevelEvent,
                                builder: (context, isVisibleLevel, child) {
                                  return CardRankingSetorial(
                                    position: positionEntity.position,
                                    score: positionEntity.score,
                                    name: positionEntity.name,
                                    isVisibleLevel: isVisibleLevel,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 13),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    }
    return Container();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return LoadingOverlay(
        isLoading: configService.isLoading,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          appBar: AppBar(
            bottom: PreferredSize(
              preferredSize: Size(double.infinity, 0),
              child: ToolbarAppComponent(
                onPressedMenu: () {},
                title: "Ranking",
              ),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Expanded(
                    child: TabsAppComponent(
                      fontSize: 16,
                      titlesTabs: ['Individual', 'Setorial'],
                      contentTabs: [
                        renderIndividualSection(),
                        renderSectoralScreen(),
                      ],
                      onChangeIndex: (index) {
                        controller.selectedFilterRanking(index);
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
