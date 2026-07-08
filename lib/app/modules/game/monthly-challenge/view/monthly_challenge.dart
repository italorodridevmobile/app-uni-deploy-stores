import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/game/monthly-challenge/view/components/card_challenge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';
import 'package:rive/rive.dart';

import '../../../../services/config.service.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../../create-challenge/enums/status_challenge.enum.dart';
import '../controller/monthly_challenge.controller.dart';

class MonthlyChallengePage extends GetView<MonthlyChallengeController> {
  final ConfigService configService = Get.find<ConfigService>();
  final ScrollController _scrollController = ScrollController();

  MonthlyChallengePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: Size(double.infinity, 0),
          child: ToolbarAppComponent(
            onPressedMenu: () {},
            title: "Metas mensais",
            showMenu: true,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColor.pantone348C,
        onPressed: () {
          controller.validCreateChallenge();
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: RefreshIndicator(
            color: AppColor.primary,
            onRefresh: () async {
              controller.getMonthlyChallenges();
            },
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(20),
                  child: ValueListenableBuilder(
                    valueListenable: controller.listChallengesOrdered,
                    builder: (context, list, child) {
                      if (controller.validateChallengesCompleted(list) ==
                          StatusCreateChallengeEnum.TODOS_COMPLETADOS) {
                        return buildIntroText(
                          title: 'Missão cumprida!',
                          subtitle:
                              'Você alcançou todas as suas metas do ano. Agora, use seus pontos para resgatar recompensas na loja.',
                        );
                      } else if (controller.validateChallengesCompleted(list) ==
                          StatusCreateChallengeEnum.NAO_COMPLETADO) {
                        return buildIntroText(
                          title: 'Estas são as suas metas do ano',
                          subtitle:
                              'Ao concluir suas metas, você receberá pontos como recompensa. Use seus pontos para resgatar recompensas na loja.',
                        );
                      } else {
                        return buildIntroText(
                          title: 'Você ainda não possui metas',
                          subtitle:
                              'Converse com seu líder para cadastrar suas metas e começar a acumular pontos. Ao concluir suas metas, seu gestor poderá recompensá-lo com pontos, que podem ser trocados por recompensas na loja.',
                        );
                      }
                    },
                  ),
                ),

                ValueListenableBuilder(
                  valueListenable: controller.listChallengesOrdered,
                  builder: (context, list, child) {
                    if (list.length > 1) {
                      return Padding(
                        padding: EdgeInsets.only(left: 18, right: 18),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          controller: _scrollController,
                          itemCount: list.length,
                          reverse: true,
                          itemBuilder: (context, index) {
                            final data = list[index];
                            return CardChallenge(
                              data: data,
                              index: index,
                              monthlyChallenges: list,
                            );
                          },
                        ),
                      );
                    } else {
                      return Obx(() {
                        return Padding(
                          padding: EdgeInsetsGeometry.symmetric(vertical: 150),
                          child: configService.isLoading == false
                              ? Column(
                                  children: [
                                    defaultIntro(),
                                    InfoListClearAppComponent(
                                      message:
                                          'Seu lider ainda não definiu metas para você.',
                                    ),
                                  ],
                                )
                              : Center(child: ProgressAppComponent()),
                        );
                      });
                    }
                  },
                ),
                SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }

  defaultIntro() {
    return Padding(
      padding: const EdgeInsets.only(left: 40, right: 40, bottom: 20),
      child: Column(
        children: [
          const SizedBox(
            width: 120,
            height: 100,
            child: RiveAnimation.asset(
              'assets/animations/bau_tesouro.riv',
              fit: BoxFit.fill,
            ),
          ),
          const SizedBox(
            width: 300,
            height: 200,
            child: RiveAnimation.asset(
              'assets/animations/montanha.riv',
              fit: BoxFit.fill,
            ),
          ),
        ],
      ),
    );
  }

  buildIntroText({required String title, required String subtitle}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        TextComponent(
          value: title,
          fontFamily: AppFont.UnimedSlab,
          textAlign: TextAlign.center,
          fontSize: 22,
          color: AppColor.pantone7722C,
          fontWeight: FontWeight.w600,
        ),
        TextComponent(
          value: subtitle,
          fontFamily: AppFont.UnimedSans,
          textAlign: TextAlign.center,
          color: AppColor.neutral2,
        ),
      ],
    );
  }
}
