import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/home/controller/home_collaborator.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/home/view/components/greeting.component.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/tabs-home/controller/home_collaborator.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/button_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/coins_counter.component.dart';
import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:app_colabora_unimedjp/app/services/profile.service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';

class ToolbarHomeComponent extends StatefulWidget {
  Function onPressedMenu;
  Function onPressedCheckIn;

  ToolbarHomeComponent({
    super.key,
    required this.onPressedMenu,
    required this.onPressedCheckIn,
  });

  @override
  State<ToolbarHomeComponent> createState() => _ToolbarHomeComponentState();
}

class _ToolbarHomeComponentState extends State<ToolbarHomeComponent>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _cardHeight;
  late Animation<Offset> _textSlide;
  final ProfileService profileService = Get.find<ProfileService>();
  final TabsHomeCollaboratorController tabsHomeController =
      Get.find<TabsHomeCollaboratorController>();
  final HomeCollaboratorController controller =
      Get.find<HomeCollaboratorController>();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    if (tabsHomeController.stopHomeAnimations.value) {
      _cardHeight = Tween<double>(
        begin: 230,
        end: 230,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

      _textSlide = Tween<Offset>(
        begin: Offset.zero,
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

      return;
    }

    _cardHeight = Tween<double>(
      begin: 200,
      end: 230,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.9),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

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
            Container(height: 320),
            AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              height: _cardHeight.value,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColor.primary,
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
                      Row(
                        children: [
                          ValueListenableBuilder(
                            valueListenable: profileService.dataProfile,
                            builder: (context, data, child) {
                              if (data != null) {
                                return GreetingComponent(
                                  data: data,
                                  profileService: profileService,
                                );
                              } else {
                                return Container();
                              }
                            },
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          CoinsCounterAppComponent(
                            colorText: AppColor.pantone7722C,
                            colorBackground: AppColor.pantone382C,
                            enableAnimation: true,
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            onPressed: () {
                              Get.toNamed(RoutesApp.NOTIFICACOES);
                            },
                            icon: Icon(
                              Icons.notifications_outlined,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            onPressed: () {
                              widget.onPressedMenu();
                            },
                            icon: SvgPicture.asset(
                              'assets/svg/menu.svg',
                              width: 15,
                              height: 15,
                              colorFilter: const ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  SlideTransition(
                    position: _textSlide,
                    child: Column(
                      children: [
                        TextComponent(
                          value: 'Você bem,',
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          fontFamily: AppFont.UnimedSlab,
                          color: Colors.white,
                        ),
                        TextComponent(
                          value: 'a gente também',
                          fontSize: 24,
                          fontWeight: FontWeight.w400,
                          fontStyle: FontStyle.normal,
                          fontFamily: AppFont.UnimedSlab,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Card de check-in
            Positioned(
              top: 170,
              right: 0,
              left: 0,
              child: Obx(() {
                final checkIns = controller.checkInService.checkInsDay;
                final blockCheckIn = controller.checkInService.blockCheckIn;

                if (blockCheckIn.value) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.only(
                          top: 24,
                          left: 24,
                          right: 24,
                          bottom: 20,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.highlight10,
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              "Não foi possível carregar seus check-ins",
                              style: TextStyle(
                                color: AppColor.neutral5,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ButtonAppComponent(
                              label: "Tentar novamente",
                              padding: const EdgeInsetsGeometry.symmetric(
                                vertical: 4,
                                horizontal: 10,
                              ),
                              color: AppColor.primary,
                              onPressed: () {
                                controller.checkInService.getAllCheckInsDay();
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }

                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () async {
                        widget.onPressedCheckIn();
                      },
                      child: Container(
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                        child: Stack(
                          children: [
                            Container(
                              decoration: const BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(24),
                                ),
                              ),
                              child: SvgPicture.asset(
                                'assets/svg/background_card_checkin_home.svg',
                              ),
                            ),
                            Positioned(
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextComponent(
                                      value: 'Check-in da saúde',
                                      color: AppColor.pantone382C,
                                      fontSize: 20,
                                      fontFamily: AppFont.UnimedSlab,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        SvgPicture.asset(
                                          checkIns.isNotEmpty
                                              ? 'assets/svg/checkin_ativo.svg'
                                              : 'assets/svg/checkin_inativo.svg',
                                          width: 14,
                                        ),
                                        const SizedBox(width: 2),
                                        TextComponent(
                                          value: 'Entrada',
                                          fontSize: 14,
                                          color: checkIns.isNotEmpty
                                              ? AppColor.pantone382C
                                              : AppColor.highligh7,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        SvgPicture.asset(
                                          checkIns.length == 2
                                              ? 'assets/svg/checkin_ativo.svg'
                                              : 'assets/svg/checkin_inativo.svg',
                                          width: 14,
                                        ),
                                        const SizedBox(width: 2),
                                        Obx(() {
                                          String? nextCheckinLimit;

                                          if (controller
                                                  .durationToNextCheckIn
                                                  .value !=
                                              null) {
                                            if (controller
                                                    .durationToNextCheckIn
                                                    .value!
                                                    .inHours >
                                                0) {
                                              nextCheckinLimit =
                                                  "${controller.durationToNextCheckIn.value!.inHours} horas";
                                            } else {
                                              nextCheckinLimit =
                                                  "${controller.durationToNextCheckIn.value!.inMinutes} min.";
                                            }
                                          }

                                          return TextComponent(
                                            value: nextCheckinLimit ?? 'Saída',
                                            fontSize: 14,
                                            color: checkIns.length == 2
                                                ? AppColor.pantone382C
                                                : AppColor.highligh7,
                                          );
                                        }),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        );
      },
    );
  }
}
