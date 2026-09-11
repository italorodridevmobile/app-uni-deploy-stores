import 'dart:io';

import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../utils/components/avatar_app.component.dart';
import '../../../../utils/components/text_app.component.dart';

class AnimatedCardsList extends StatefulWidget {
  final List<File?> icons;
  final List<String> labels;
  final void Function(int index)? onCardPressed;

  const AnimatedCardsList({
    super.key,
    required this.icons,
    required this.labels,
    this.onCardPressed,
  });

  @override
  State<AnimatedCardsList> createState() => _AnimatedCardsListState();
}

class _AnimatedCardsListState extends State<AnimatedCardsList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildCard({
    required int index,
    required File? image,
    required String label,
  }) {
    final startInterval = index * 0.1;
    final endInterval = startInterval + 0.5;

    final offsetAnimation =
        Tween<Offset>(begin: const Offset(0, -0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(startInterval, endInterval, curve: Curves.easeOut),
          ),
        );

    final opacityAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(startInterval, endInterval, curve: Curves.easeOut),
      ),
    );

    return Container(
      margin: EdgeInsets.only(top: 16),
      child: FadeTransition(
        opacity: opacityAnimation,
        child: SlideTransition(
          position: offsetAnimation,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(25),
              onTap: () {
                widget.onCardPressed?.call(index);
              },
              child: Container(
                constraints: const BoxConstraints(minHeight: 60),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColor.highlight6, width: 1),
                  color: AppColor.background,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    if (image != null) AvatarAppComponent(imageUrl: image.path, radius: 25)
                    else Icon(Icons.image, color: AppColor.neutral1, size: 50,),
                    const SizedBox(width: 20),
                    Expanded(
                      child: TextAppComponent(
                        value: label,
                        fontWeight: FontWeight.w400,
                        color: AppColor.pantone7722C,
                        fontFamily: AppFont.UnimedSans,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.labels.length,
      itemBuilder: (context, index) {
        return _buildCard(
          index: index,
          image: widget.icons[index],
          label: widget.labels[index],
        );
      },
    );
  }
}
