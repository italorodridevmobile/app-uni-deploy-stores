import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/jobportal/professional_experience.model.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../../../utils/extensions/date_time_extensions.dart';

class ExperienceItemCardComponent extends StatelessWidget {
  final ProfessionalExperienceModel data;

  /// Sem [onEdit]/[onRemove] o card é somente leitura (ex.: currículo de um
  /// talento visto pelo coordenador).
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;

  const ExperienceItemCardComponent({
    super.key,
    required this.data,
    this.onEdit,
    this.onRemove,
  });

  String _period() {
    final start = DateTime.tryParse(data.dataInicial);
    final startLabel = start != null ? start.formatDatePT() : '';
    if (data.trabalhoAtualmente) return '$startLabel - Atual';
    final end = data.dataFinal != null ? DateTime.tryParse(data.dataFinal!) : null;
    return '$startLabel - ${end != null ? end.formatDatePT() : ''}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.neutral3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextAppComponent(
                      value: data.cargo,
                      fontWeight: FontWeight.w800,
                      fontFamily: AppFont.UnimedSlab,
                      color: AppColor.pantone7722C,
                      fontSize: 15,
                    ),
                    TextAppComponent(
                      value: '${data.empresa} • ${data.area}',
                      fontSize: 13,
                      color: AppColor.pantone348C,
                    ),
                  ],
                ),
              ),
              if (onEdit != null)
                IconButton(
                  onPressed: onEdit,
                  icon: Icon(Icons.edit_outlined, color: AppColor.pantone348C, size: 20),
                ),
              if (onRemove != null)
                IconButton(
                  onPressed: onRemove,
                  icon: Icon(Icons.delete_outline, color: AppColor.danger, size: 20),
                ),
            ],
          ),
          TextAppComponent(value: _period(), fontSize: 12, color: AppColor.neutral1),
          const SizedBox(height: 8),
          TextAppComponent(
            value: data.principaisAtividades,
            fontSize: 13,
            color: AppColor.neutral1,
          ),
          if (data.principaisResultados != null &&
              data.principaisResultados!.isNotEmpty) ...[
            const SizedBox(height: 6),
            TextAppComponent(
              value: 'Resultados: ${data.principaisResultados}',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColor.pantone348C,
            ),
          ],
        ],
      ),
    );
  }
}
