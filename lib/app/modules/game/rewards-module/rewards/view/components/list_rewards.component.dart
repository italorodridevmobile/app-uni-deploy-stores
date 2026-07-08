import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../config/colors/colors.dart';
import '../../../../../../config/fonts/fonts.dart';
import '../../../../../../data/models/game/reward.model.dart';
import '../../../../../../routers/app_routers.dart';
import '../../../../../utils/components/avatar_app.component.dart';
import '../../../../../utils/components/text_app.component.dart';
import '../../../../../utils/extensions/convert.extencion.dart';
import '../../../detail_reward/components/price_product_reward.component.dart';

class CardsListRewards extends StatelessWidget {
  final List<RewardModel> rewards;
  final int numberItems;

  const CardsListRewards({
    super.key,
    required this.rewards,
    required this.numberItems,
  });

  Widget _buildCard({
    required RewardModel reward,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(25),
          child: Container(
            height: 120,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColor.neutral2.withAlpha(80),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // avatar + título
                Row(
                  children: [
                    FutureBuilder(
                      future: ConvertData.base64ToFile(
                        reward.banner.toString(),
                        '${reward.title}.png',
                      ),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        }

                        if (snapshot.hasError || snapshot.data == null) {
                          return Container(
                            height: 50,
                            width: 50,
                            decoration: BoxDecoration(
                              color: AppColor.neutral2,
                              borderRadius: BorderRadius.circular(100),
                            ),
                          );
                        }

                        final file = snapshot.data!;

                        return AvatarAppComponent(
                          imageUrl:
                              file.path, // <-- usa o caminho real do arquivo
                          radius: 25,
                        );
                      },
                    ),

                    const SizedBox(width: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextAppComponent(
                          value: _resumeTitle(reward),
                          fontWeight: FontWeight.w700,
                          color: AppColor.pantone348C,
                          fontFamily: AppFont.UnimedSlab,
                          fontSize: 15,
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Row(
                            children: [
                              PriceProductAppComponent(
                                colorBackground: AppColor.pantone382C,
                                colorText: AppColor.pantone7722C,
                                enableAnimation: true,
                                price: reward.price!,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextAppComponent(
                          value: 'Ver detalhes',
                          color: AppColor.pantone348C,
                          fontSize: 12,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _resumeTitle(RewardModel reward) {
    final text = reward.title.toString();
    return text.length > 25 ? '${text.substring(0, 25)}...' : text;
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: numberItems,
      itemBuilder: (context, index) {
        final reward = rewards[index];
        return _buildCard(
          reward: reward,
          onPressed: () {
            Get.toNamed(RoutesApp.DETALHES_RECOMPENSA, arguments: reward);
          },
        );
      },
    );
  }
}
