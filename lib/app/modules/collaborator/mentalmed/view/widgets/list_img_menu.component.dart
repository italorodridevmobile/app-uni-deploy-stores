import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/data/models/collaborator/benefit_mentalmed.model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';
import '../../../tabs-home/controller/home_collaborator.controller.dart';

class AnimatedImgCardsListMentalMed extends StatefulWidget {
  final List<BenefitMentalMedModel> dataBenefits;
  final Function onPressed;

  const AnimatedImgCardsListMentalMed({
    super.key,
    required this.dataBenefits,
    required this.onPressed,
  });

  @override
  State<AnimatedImgCardsListMentalMed> createState() =>
      _AnimatedImgCardsListState();
}

class _AnimatedImgCardsListState extends State<AnimatedImgCardsListMentalMed>
    with SingleTickerProviderStateMixin {
  final TabsHomeCollaboratorController tabsHomeController = Get.find<TabsHomeCollaboratorController>();

  late AnimationController _controller;
  final double cardHeight = 230;
  final double spacing = 10;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    Future.delayed(const Duration(milliseconds: 300), () {
      _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget card({
    required String img,
    required String title,
    required String description,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: const BorderRadius.all(Radius.circular(25)),
        child: Container(
          height: cardHeight,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColor.pantone348C.withAlpha(30),
            borderRadius: BorderRadius.all(Radius.circular(25)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              img != ''
                  ? Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      height: 200,
                      width: 80,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          img,
                          height: 180,
                          width: 80,
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                  : Container(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const SizedBox(width: 8),
                      TextComponent(
                        value: title,
                        fontWeight: FontWeight.w800,
                        color: AppColor.pantone7722C,
                        fontFamily: AppFont.UnimedSans,
                        fontSize: 18,
                      ),
                    ],
                  ),
                  SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 200,
                        child: TextComponent(
                          value: description,
                          fontWeight: FontWeight.w400,
                          color: AppColor.pantone7722C,
                          fontFamily: AppFont.UnimedSans,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(right: 10),
                child: Icon(
                  Icons.arrow_forward_ios,
                  color: AppColor.pantone348C,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: (cardHeight + spacing) * widget.dataBenefits.length,
      child: Stack(
        children: List.generate(widget.dataBenefits.length, (index) {
          var startTop = 0.0;
          final endTop = index * (cardHeight + spacing);

          final startInterval = index * 0.1;
          final endInterval = startInterval + 0.5;

          if (tabsHomeController.stopHomeAnimations.value) {
            startTop = endTop;
          }

          final animation = Tween<double>(begin: startTop, end: endTop).animate(
            CurvedAnimation(
              parent: _controller,
              curve: Interval(
                startInterval,
                endInterval,
                curve: Curves.easeOut,
              ),
            ),
          );

          var startOpacity = 0.0;

          if (tabsHomeController.stopHomeAnimations.value) {
            startOpacity = 1;
          }

          final opacity = Tween<double>(begin: startOpacity, end: 1).animate(
            CurvedAnimation(
              parent: _controller,
              curve: Interval(
                startInterval,
                endInterval,
                curve: Curves.easeOut,
              ),
            ),
          );

          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Positioned(
                top: animation.value,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: opacity.value,
                  child: card(
                    img: widget.dataBenefits[index].img.toString(),
                    title: widget.dataBenefits[index].title.toString(),
                    description: widget.dataBenefits[index].description
                        .toString(),
                    onPressed: () {
                      widget.onPressed(widget.dataBenefits[index]);
                    },
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
