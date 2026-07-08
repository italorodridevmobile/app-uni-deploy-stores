import 'dart:async';

import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';

import '../../../services/coins.service.dart';
import '../../collaborator/tabs-home/controller/home_collaborator.controller.dart';
import '../../game/points/enums/level_ranking.enum.dart';

class CoinsCounterAppComponent extends StatefulWidget {
  final Color? colorText;
  final Color? colorBackground;

  final bool enableAnimation;

  const CoinsCounterAppComponent({
    super.key,
    required this.colorText,
    required this.colorBackground,
    this.enableAnimation = false
  });

  @override
  State<CoinsCounterAppComponent> createState() =>
      _CoinsCounterAppComponentState();
}

class _CoinsCounterAppComponentState
    extends State<CoinsCounterAppComponent> {
  final CoinsService coinsService = Get.find<CoinsService>();
  final TabsHomeCollaboratorController tabsHomeController =
      Get.find<TabsHomeCollaboratorController>();

  bool showRanking = true;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    _handleAnimation();
  }

  void _handleAnimation() {
    if (widget.enableAnimation) {
      timer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (mounted) {
          setState(() {
            showRanking = !showRanking;
          });
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant CoinsCounterAppComponent oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.enableAnimation && timer == null) {
      _handleAnimation();
    } else if (!widget.enableAnimation) {
      timer?.cancel();
      timer = null;
      showRanking = true;
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () {
        Get.toNamed(RoutesApp.PONTOS);
      },
      child: Obx(() {
        final coins = coinsService.coins.value;
        final rankingLabel =
            LevelRankingEnum.fromPoints(coins).label;

        final textToShow = widget.enableAnimation
            ? (showRanking ? 'Nível $rankingLabel' : '${coins.toString()} Pontos')
            : rankingLabel;

        return Container(
          padding: EdgeInsets.all(5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            color: widget.colorBackground ?? AppColor.pantone382C,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: TextComponent(
              key: ValueKey(textToShow),
              value: textToShow,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              fontFamily: AppFont.UnimedSlab,
              color: widget.colorText ?? AppColor.pantone7722C,
            ),
          ),
        );
      }),
    );
  }
}