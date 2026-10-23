import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../utils/components/text_app.component.dart';

/// Status do anúncio para o autor (aba "Meus anúncios" e detalhe).
class ClassifiedStatusBadgeComponent extends StatelessWidget {
  final String? status;

  const ClassifiedStatusBadgeComponent({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'APROVADO' => ('Publicado', AppColor.pantone348C),
      'PENDENTE' => ('Em análise', AppColor.pantone1585C),
      'REPROVADO' => ('Reprovado', Colors.red.shade700),
      'ENCERRADO' => ('Encerrado', AppColor.neutral1),
      _ => ('', AppColor.neutral1),
    };
    if (label.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextAppComponent(
        value: label,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }
}
