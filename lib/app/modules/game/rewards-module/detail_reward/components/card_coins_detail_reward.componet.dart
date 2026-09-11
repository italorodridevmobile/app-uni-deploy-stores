import 'package:app_colabora_unimedjp/app/modules/utils/extensions/coins_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/game/reward.model.dart';
import '../../../../utils/components/text_app.component.dart';

class CardCoinsDetailRewardComponent extends StatefulWidget {
  RewardModel data;

  CardCoinsDetailRewardComponent({super.key, required this.data});

  @override
  State<CardCoinsDetailRewardComponent> createState() =>
      _CardCoinsDetailRewardComponentState();
}

class _CardCoinsDetailRewardComponentState
    extends State<CardCoinsDetailRewardComponent> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColor.pantone348C,
                borderRadius: BorderRadius.all(Radius.circular(24)),
              ),
              child: SvgPicture.asset(
                'assets/svg/background_black_card_checkin_rewards.svg',
              ),
            ),
            Positioned(
              right: 0,
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.all(2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CoinsCounterDetailReward(coins: widget.data.price!),
                    TextComponent(
                      textAlign: TextAlign.center,
                      value: 'Pontos necessários',
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: AppFont.UnimedSans,
                      fontWeight: FontWeight.w400,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextAppComponent(
                          value: 'Total disponível: ${widget.data.stock}',
                          fontFamily: AppFont.UnimedSans,
                          fontWeight: FontWeight.w600,
                          textAlign: TextAlign.center,
                          color: AppColor.pantone382C,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CoinsCounterDetailReward extends StatelessWidget {
  final int coins;

  const CoinsCounterDetailReward({super.key, required this.coins});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        TweenAnimationBuilder<int>(
          tween: IntTween(begin: 0, end: coins),
          duration: const Duration(seconds: 1), // tempo da animação
          builder: (context, value, child) {
            return TextComponent(
              value: coins.toString(),
              fontSize: 40,
              fontWeight: FontWeight.w700,
              color: AppColor.pantone382C,
            );
          },
        ),
      ],
    );
  }
}
