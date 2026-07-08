import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../services/config.service.dart';
import '../../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../../utils/components/progress_app.component.dart';
import '../../../../utils/components/text_app.component.dart';
import '../controller/rewards.controller.dart';
import 'components/list_rewards.component.dart';
import 'components/toolbar_rewards.component.dart';

class RewardsPage extends GetView<RewardsController> {
  final ConfigService configService = Get.find<ConfigService>();

  RewardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              ToolbarRewardsComponent(ctrl: controller),
              Padding(
                padding: EdgeInsetsGeometry.only(
                  left: 18,
                  right: 18,
                  bottom: 10,
                ),
                child: Row(
                  children: [
                    ValueListenableBuilder(
                      valueListenable: controller.listRewards,
                      builder: (context, list, child) {
                        if (list.isNotEmpty) {
                          return TextAppComponent(
                            value: 'Recompensas',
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
              const SizedBox(height: 15),
              ValueListenableBuilder(
                valueListenable: controller.listRewards,
                builder: (context, list, child) {
                  if (list.isNotEmpty) {
                    return Padding(
                      padding: EdgeInsets.only(left: 18, right: 18),
                      child: CardsListRewards(
                        rewards: list,
                        numberItems: list.length,
                      ),
                    );
                  } else {
                    return Obx(() {
                      return Padding(
                        padding: EdgeInsetsGeometry.symmetric(vertical: 150),
                        child: configService.isLoading == false
                            ? InfoListClearAppComponent(
                                message: 'Produtos indisponíveis no momento.',
                              )
                            : Center(child: ProgressAppComponent()),
                      );
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
