import 'dart:async';

import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../points/enums/level_ranking.enum.dart';

class PriceProductAppComponent extends StatefulWidget {
  final Color? colorText;
  final Color? colorBackground;

  final bool enableAnimation;
  int price;

  PriceProductAppComponent({
    super.key,
    required this.colorText,
    required this.colorBackground,
    this.enableAnimation = false,
    required this.price,
  });

  @override
  State<PriceProductAppComponent> createState() =>
      _PriceProductAppComponentState();
}

class _PriceProductAppComponentState extends State<PriceProductAppComponent> {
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
  void didUpdateWidget(covariant PriceProductAppComponent oldWidget) {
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
    final rankingLabel = LevelRankingEnum.fromPoints(widget.price).label;

    final textToShow = widget.enableAnimation
        ? (showRanking
              ? 'Nível $rankingLabel'
              : '${widget.price.toString()} Pontos')
        : rankingLabel;

    return Container(
      padding: EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: widget.colorBackground ?? AppColor.pantone382C,
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            'assets/svg/coracao.svg',
            width: 13,
            height: 13,
            colorFilter: const ColorFilter.mode(
              AppColor.pantone7722C,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(width: 5),
          AnimatedSwitcher(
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
        ],
      ),
    );
  }
}
