import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/game/reward.model.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import 'components/card_coins_detail_reward.componet.dart';
import 'components/toolbar_detail_rewards.component.dart';
import 'controller/detail_reward.controller.dart';

class DetailRewardPage extends GetView<DetailRewardController> {
  DetailRewardPage({super.key});

  final ConfigService configService = Get.find<ConfigService>();

  @override
  Widget build(BuildContext context) {
    RewardModel dataReward = Get.arguments;

    return Obx(() {
      return LoadingOverlay(
        isLoading: configService.isLoading,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ToolbarDetailRewardComponent(
                    urlImage: dataReward.banner.toString(),
                    title: dataReward.title.toString(),
                  ),
                  const SizedBox(height: 10),
                  TextAppComponent(
                    value: dataReward.descriptions.toString(),
                    fontFamily: AppFont.UnimedSans,
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    color: AppColor.pantone7722C,
                  ),
                  const SizedBox(height: 20),
                  CardCoinsDetailRewardComponent(data: dataReward),
                  const SizedBox(height: 30),
                  Padding(
                    padding: EdgeInsetsGeometry.only(left: 40, right: 40),
                    child: Row(
                      children: [
                        Expanded(
                          child: ButtonAppComponent(
                            label: 'Resgatar agora',
                            padding: EdgeInsetsGeometry.symmetric(
                              horizontal: 10,
                            ),
                            borderRadius: 12,
                            onPressed: () {
                              controller.validRescueReward(reward: dataReward);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
