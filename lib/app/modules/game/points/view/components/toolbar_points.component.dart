import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/services/coins.service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../enums/level_ranking.enum.dart';

class ToolbarPointsComponent extends StatefulWidget {
  ToolbarPointsComponent({super.key});

  @override
  State<ToolbarPointsComponent> createState() => _ToolbarPointsComponentState();
}

class _ToolbarPointsComponentState extends State<ToolbarPointsComponent>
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
        return Obx(() {
          final coins = coinsService.coins;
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: 80,
                          child: IconButton(
                            iconSize: 20,
                            onPressed: () {
                              Get.back();
                            },
                            icon: Icon(
                              Icons.arrow_back_ios,
                              color: AppColor.pantone7722C,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: TextComponent(
                              value: 'Pontuação',
                              fontSize: 14,
                              color: AppColor.pantone7722C,
                            ),
                          ),
                        ),

                        SizedBox(
                          width: 80,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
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
                                  text: 'Seu nível atual é ',
                                  style: TextStyle(
                                    fontFamily: AppFont.UnimedSlab,
                                    color: AppColor.pantone348C,
                                  ),
                                ),
                                TextSpan(
                                  text: LevelRankingEnum.fromPoints(
                                    coins.value,
                                  ).label,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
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
                                'Continue acumulando pontos para subir de nível e resgatar recompensas.',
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
                                TextAppComponent(
                                  textAlign: TextAlign.center,
                                  value: '${coins.value}',
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontFamily: AppFont.UnimedSlab,
                                  fontWeight: FontWeight.w800,
                                ),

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
        });
      },
    );
  }
}
