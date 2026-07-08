import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';

class ToolbarQuestionnaireComponent extends StatefulWidget {
  final String? screenName;
  final Widget child;
  Function? onPressedBack;
  bool showbackButton;

  ToolbarQuestionnaireComponent({
    this.screenName,
    super.key,
    required this.child,
    this.onPressedBack,
    this.showbackButton = false,
  });

  @override
  State<ToolbarQuestionnaireComponent> createState() =>
      _ToolbarIntegratedBackgroundStateComponent();
}

class _ToolbarIntegratedBackgroundStateComponent
    extends State<ToolbarQuestionnaireComponent>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _cardHeight;

  final double TOOLBAR_HEIGHT = 56;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _cardHeight = Tween<double>(
      begin: 200 - TOOLBAR_HEIGHT,
      end: 230 - TOOLBAR_HEIGHT,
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
            Container(height: 320 - TOOLBAR_HEIGHT), // altura total da área
            // Card verde animado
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
            ),

            // Card de check-in
            widget.child,
          ],
        );
      },
    );
  }
}
