import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../../../config/colors/colors.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/club.controller.dart';

class ClubPage extends GetView<ClubController> {
  const ClubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            onPressedMenu: () {},
            onPressedBack: () => Navigator.pop(context),
            showMenu: false,
            title: "Meu Uni Clube",
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return Center(child: ProgressAppComponent());
          }

          final bytes = controller.pdfBytes.value;
          if (controller.isUnavailable.value || bytes == null) {
            return _UnavailableState(onRetry: controller.loadDataClub);
          }

          return SfPdfViewer.memory(bytes);
        }),
      ),
    );
  }
}

class _UnavailableState extends StatelessWidget {
  const _UnavailableState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.card_giftcard_outlined,
              size: 56,
              color: AppColor.pantone348C,
            ),
            const SizedBox(height: 16),
            TextAppComponent(
              value: 'Catálogo indisponível no momento',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColor.pantone7722C,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            TextAppComponent(
              value:
                  'Não foi possível carregar os benefícios do Uni Clube. '
                  'Tente novamente em instantes.',
              color: AppColor.neutral1,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ButtonAppComponent(
                label: 'Tentar novamente',
                color: AppColor.pantone382C,
                textColor: AppColor.secondary,
                onPressed: onRetry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
