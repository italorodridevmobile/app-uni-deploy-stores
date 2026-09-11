import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/game/rewards-module/rewards/controller/rewards.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/coins_counter.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/coins_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../../../config/colors/colors.dart';
import '../../../../../../routers/app_routers.dart';
import '../../../../../../services/coins.service.dart';
import '../../../../../utils/components/text_app.component.dart';

class ToolbarRewardsComponent extends StatefulWidget {
  RewardsController ctrl;

  ToolbarRewardsComponent({super.key, required this.ctrl});

  @override
  State<ToolbarRewardsComponent> createState() =>
      _ToolbarRewardsComponentState();
}

class _ToolbarRewardsComponentState extends State<ToolbarRewardsComponent>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _cardHeight;
  late Animation<Offset> _textSlide;
  final CoinsService coinsService = Get.find<CoinsService>();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _cardHeight = Tween<double>(
      begin: 230,
      end: 280,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.9), // começa mais para baixo
      end: Offset.zero, // posição normal
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // inicia animação com um pequeno atraso
    Future.delayed(const Duration(milliseconds: 300), () {
      _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Stack(
          children: [
            Container(height: 330),
            AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              height: _cardHeight.value,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColor.pantone382C,
                borderRadius: const BorderRadius.only(
                  bottomRight: Radius.circular(25),
                  bottomLeft: Radius.circular(25),
                ),
              ),
              child: Column(
                children: [
                  // Row do nome
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: 100,
                        child: IconButton(
                          iconSize: 20,
                          onPressed: () {
                            Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
                          },
                          icon: Icon(Icons.arrow_back_ios, color: AppColor.pantone7722C),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: TextComponent(
                            value: 'Recompensas',
                            fontSize: 14,
                            color: AppColor.pantone7722C,
                          ),
                        ),
                      ),

                      SizedBox(
                        width: 100,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            CoinsCounterAppComponent(
                              colorText: Colors.white,
                              colorBackground: AppColor.pantone348C,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Texto animado
                  SlideTransition(
                    position: _textSlide,
                    child: Column(
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: TextStyle(fontSize: 24),
                            children: [
                              TextSpan(
                                text: 'Acumule ',
                                style: TextStyle(
                                  fontFamily: AppFont.UnimedSlab,
                                  color: AppColor.pantone348C,
                                ),
                              ),
                              TextSpan(
                                text: 'Pontos',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontFamily: AppFont.UnimedSlab,
                                  color: AppColor.pantone348C,
                                ),
                              ),
                              TextSpan(
                                text: ' e \ntroque por recompensas',
                                style: TextStyle(
                                  fontFamily: AppFont.UnimedSlab,
                                  color: AppColor.pantone348C,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 10),
                        TextAppComponent(
                          textAlign: TextAlign.center,
                          value:
                              'Faça check-ins diários e cumpra \ndesafios mensais para ganhar pontos.',
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          fontStyle: FontStyle.normal,
                          fontFamily: AppFont.UnimedSans,
                          color: AppColor.pantone7722C,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Card de check-in
            Positioned(
              top: 200,
              right: 0,
              left: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          color: AppColor.pantone348C,
                          borderRadius: BorderRadius.all(Radius.circular(24)),
                        ),
                        child: SvgPicture.asset(
                          'assets/svg/background_card_checkin_rewards.svg',
                        ),
                      ),
                      Positioned(
                        right: 0,
                        left: 0,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              TextAppComponent(
                                textAlign: TextAlign.center,
                                value: 'Você tem',
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: AppFont.UnimedSans,
                              ),
                              Obx(() {
                                final coins = coinsService.coins;
                                return TextAppComponent(
                                  textAlign: TextAlign.center,
                                  value: coins.value.toString(),
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontFamily: AppFont.UnimedSlab,
                                  fontWeight: FontWeight.w800,
                                );
                              }),

                              TextAppComponent(
                                textAlign: TextAlign.center,
                                value: 'Pontos acumulados',
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: AppFont.UnimedSans,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  showMenu(BuildContext context) {
    Get.toNamed(RoutesApp.MENU);
  }
}
