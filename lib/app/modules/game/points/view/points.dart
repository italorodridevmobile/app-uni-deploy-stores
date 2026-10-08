import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/game/points/enums/level_ranking.enum.dart';
import 'package:app_colabora_unimedjp/app/modules/game/points/view/components/ranking_linear_progress.component.dart';
import 'package:app_colabora_unimedjp/app/modules/game/points/view/components/toolbar_points.component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';

import '../../../../services/coins.service.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/tab_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../controller/points.controller.dart';
import 'components/card_cicle.component.dart';
import 'components/info_title_cicle.component.dart';
import 'components/list_points.component.dart';
import 'components/list_purchase.component.dart';

class PointsPage extends GetView<PointsController> {
  final ConfigService configService = Get.find<ConfigService>();
  final CoinsService coinsService = Get.find<CoinsService>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              ToolbarPointsComponent(),
              Padding(
                padding: EdgeInsets.all(8),
                child: TextAppComponent(
                  value: getIntervalLabel(DateTime.now()),
                  fontWeight: FontWeight.w600,
                  fontFamily: AppFont.UnimedSlab,
                  color: AppColor.pantone1585C,
                ),
              ),
              Padding(
                padding: EdgeInsetsGeometry.all(16),
                child: Obx(() {
                  final coins = coinsService.coins;
                  return RankingLinearProgress(
                    currentValue: coins.value,
                    steps: [
                      LevelRankingEnum.iniciante,
                      LevelRankingEnum.bronze,
                      LevelRankingEnum.prata,
                      LevelRankingEnum.ouro,
                    ],
                  );
                }),
              ),
              Padding(
                padding: EdgeInsetsGeometry.only(
                  left: 18,
                  right: 18,
                  bottom: 10,
                ),
                child: Row(
                  children: [
                    ValueListenableBuilder(
                      valueListenable: controller.listHistoricPoints,
                      builder: (context, list, child) {
                        if (list.isNotEmpty) {
                          return TextAppComponent(
                            value: 'Pontuação',
                            fontFamily: AppFont.UnimedSlab,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColor.pantone348C,
                          );
                        } else {
                          return Container();
                        }
                      },
                    ),
                  ],
                ),
              ),

              TabsAppComponent(
                fontSize: 18,
                titlesTabs: ['Sobre', 'Resgates', 'Histórico'],
                contentTabs: [
                  buildInfo(),
                  buildPurchases(),
                  buildHistoricPoints(),
                ],
                onChangeIndex: (index) {},
              ),
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }

  buildInfo() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        /*
        Padding(
          padding: EdgeInsets.only(left: 16, right: 16),
          child: TextAppComponent(
            value:
                'Cada nível vale um acrescimo no saldo do VR.',
            textAlign: TextAlign.center,
            fontSize: 18,
            color: AppColor.pantone348C,
            fontWeight: FontWeight.w800,
          ),
        ),
        */
        SizedBox(height: 10),
        /* 
        Padding(
          padding: EdgeInsets.only(left: 16, right: 16),
          child: TextAppComponent(
            value:
                'A recompensa do ranking é um aumento no saldo do VR para quem estiver nos níveis Bronze, Prata e Ouro.',
            textAlign: TextAlign.center,
            fontSize: 16,
            color: AppColor.neutral2,
          ),
        ),
        */
        Padding(
          padding: EdgeInsets.all(16),
          child: TextAppComponent(
            value: 'Pontuação necessária para alcançar cada nível',
            fontSize: 18,
            textAlign: TextAlign.center,
            fontWeight: FontWeight.bold,
            color: AppColor.pantone348C,
          ),
        ),
        SizedBox(height: 10),
        Divider(height: 0, color: AppColor.neutral3),
        buildCardInfoLevel(LevelRankingEnum.bronze.minPoints),
        Divider(height: 0, color: AppColor.neutral3),
        buildCardInfoLevel(LevelRankingEnum.prata.minPoints),
        Divider(height: 0, color: AppColor.neutral3),
        buildCardInfoLevel(LevelRankingEnum.ouro.minPoints),
        Divider(height: 0, color: AppColor.neutral3),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: TextAppComponent(
                value: 'Como funcionam os resgates?',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColor.pantone348C,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: CardCycleComponent(
                      title: 'Jan - Abr',
                      period: '1º ciclo',
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: CardCycleComponent(
                      title: 'Mai - Ago',
                      period: '2º ciclo',
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: CardCycleComponent(
                      title: 'Set - Dez',
                      period: '3º ciclo',
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),
            InfoTile(
              icon: Icons.refresh_outlined,
              text: 'Você pode realizar 1 resgate por ciclo.',
            ),
            InfoTile(
              icon: Icons.calendar_today_outlined,
              text: 'Total de até 3 resgates por ano.',
            ),
            InfoTile(
              icon: Icons.emoji_events_outlined,
              text:
                  'Ao final de cada ciclo, os pontos são zerados e há premiações para níveis Bronze, Prata e Ouro.',
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: TextAppComponent(
                value:
                    'A premiação pode variar. Para mais informações, entre em contato com o DHO.',
                fontSize: 14,
                color: AppColor.neutral2,
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/images/mockup_vr.png', width: 150),
              ],
            ),
            SizedBox(height: 10),
          ],
        ),
      ],
    );
  }

  Widget buildPurchases() {
    return Column(
      children: [
        Divider(height: 0, color: AppColor.neutral2),
        SizedBox(
          height: 600,
          child: ValueListenableBuilder(
            valueListenable: controller.listHistoricPurchase,
            builder: (context, list, child) {
              return list.isNotEmpty
                  ? Padding(
                      padding: EdgeInsets.only(left: 18, right: 18),
                      child: CardsListPurchase(
                        purchases: list,
                        numberItems: list.length,
                      ),
                    )
                  : Obx(() {
                      final isLoading = configService.isLoading;
                      return Padding(
                        padding: EdgeInsetsGeometry.all(10),
                        child: isLoading
                            ? ProgressAppComponent()
                            : InfoListClearAppComponent(
                                message:
                                    'Nenhuma recompensa resgatada \nna lojinha até o momento',
                              ),
                      );
                    });
            },
          ),
        ),
        Divider(height: 0, color: AppColor.neutral2),
      ],
    );
  }

  Widget buildHistoricPoints() {
    return Column(
      children: [
        Divider(height: 0, color: AppColor.neutral2),
        SizedBox(
          height: 600,
          child: ValueListenableBuilder(
            valueListenable: controller.listHistoricPoints,
            builder: (context, list, child) {
              if (list.isEmpty) {
                return Obx(() {
                  final isLoading = configService.isLoading;
                  return Padding(
                    padding: EdgeInsetsGeometry.all(10),
                    child: isLoading
                        ? ProgressAppComponent()
                        : InfoListClearAppComponent(
                            message: 'Nenhum ponto resgatado\n até o momento',
                          ),
                  );
                });
              }

              // ScrollMetricsNotification cobre o caso em que a página carregada
              // não preenche a altura da lista (sem rolagem não há
              // ScrollNotification e as próximas páginas nunca seriam buscadas).
              return NotificationListener<ScrollMetricsNotification>(
                onNotification: (metricsInfo) {
                  _loadMoreIfNearEnd(metricsInfo.metrics);
                  return false;
                },
                child: NotificationListener<ScrollUpdateNotification>(
                  onNotification: (scrollInfo) {
                    _loadMoreIfNearEnd(scrollInfo.metrics);
                    return false;
                  },
                  child: ValueListenableBuilder<bool>(
                    valueListenable: controller.isLoadingMorePointsEvent,
                    builder: (context, isLoadingMore, _) {
                      return Padding(
                        padding: EdgeInsets.only(left: 18, right: 18),
                        child: CardsListPoints(
                          points: list,
                          numberItems: list.length,
                          paginated: true,
                          isLoadingMore: isLoadingMore,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
        Divider(height: 0, color: AppColor.neutral2),
      ],
    );
  }

  void _loadMoreIfNearEnd(ScrollMetrics metrics) {
    if (metrics.axis == Axis.vertical &&
        metrics.pixels >= metrics.maxScrollExtent - 200) {
      controller.loadMoreHistoricPoints();
    }
  }

  Widget buildCardInfoLevel(int coins) {
    return Container(
      margin: EdgeInsets.only(left: 30, right: 30),
      child: Padding(
        padding: EdgeInsets.only(bottom: 10, top: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: EdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: AppColor.pantone382C,
              ),
              child: TextComponent(
                value: LevelRankingEnum.fromPoints(coins).label,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                fontFamily: AppFont.UnimedSlab,
                color: AppColor.pantone7722C,
              ),
            ),
            TextAppComponent(
              fontSize: 16,
              fontFamily: AppFont.UnimedSans,
              fontWeight: FontWeight.w800,
              color: AppColor.pantone7722C,
              value:
                  'Pontos necessários: ${LevelRankingEnum.fromPoints(coins).minPoints.toString()}',
            ),
          ],
        ),
      ),
    );
  }

  String getIntervalLabel(DateTime date) {
    final year = date.year;

    if (date.month <= 4) {
      return 'Disputado entre 1 de janeiro a 30 de abril de $year';
    } else if (date.month <= 8) {
      return 'Disputado entre 1 de maio a 31 de agosto de $year';
    } else {
      return 'Disputado entre 1 de setembro a 31 de dezembro de $year';
    }
  }
}
