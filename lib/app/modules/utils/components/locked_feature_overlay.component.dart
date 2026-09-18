import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config/colors/colors.dart';
import '../../../routers/app_routers.dart';
import 'button_app.component.dart';
import 'text_app.component.dart';

/// Bloqueia visualmente o conteúdo em [child] com uma camada cinza e uma
/// mensagem, usado nas telas do jobportal que só devem ficar acessíveis
/// depois que o currículo interno estiver 100% preenchido.
class LockedFeatureOverlayComponent extends StatelessWidget {
  const LockedFeatureOverlayComponent({
    super.key,
    required this.isLocked,
    required this.child,
    this.message =
        'Complete 100% do seu currículo interno para liberar esta função.',
  });

  final bool isLocked;
  final Widget child;
  final String message;

  static const List<double> _grayscaleMatrix = [
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];

  @override
  Widget build(BuildContext context) {
    if (!isLocked) return child;

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ColorFiltered(
              colorFilter: const ColorFilter.matrix(_grayscaleMatrix),
              child: Opacity(opacity: 0.4, child: child),
            ),
          ),
        ),
        Positioned.fill(
          child: Container(
            color: Colors.black.withAlpha(15),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(30),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 36,
                    color: AppColor.pantone348C,
                  ),
                  const SizedBox(height: 12),
                  TextAppComponent(
                    value: message,
                    fontSize: 13,
                    textAlign: TextAlign.center,
                    color: AppColor.neutral1,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ButtonAppComponent(
                      label: 'Completar currículo',
                      padding: const EdgeInsets.all(0),
                      onPressed: () => Get.toNamed(RoutesApp.JOBPORTAL_PROFILE),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
