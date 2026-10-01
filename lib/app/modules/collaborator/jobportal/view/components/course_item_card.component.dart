import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/jobportal/course.model.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../../../utils/extensions/date_time_extensions.dart';

class CourseItemCardComponent extends StatelessWidget {
  final CourseModel data;

  /// Sem [onEdit]/[onRemove] o card é somente leitura (ex.: currículo de um
  /// talento visto pelo coordenador).
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;

  const CourseItemCardComponent({
    super.key,
    required this.data,
    this.onEdit,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(data.data);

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
                      value: data.nome,
                      fontWeight: FontWeight.w800,
                      fontFamily: AppFont.UnimedSlab,
                      color: AppColor.pantone7722C,
                      fontSize: 15,
                    ),
                    TextAppComponent(
                      value: data.instituicao,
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
          if (date != null)
            TextAppComponent(
              value: date.formatDatePT(),
              fontSize: 12,
              color: AppColor.neutral1,
            ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (data.cargaHoraria != null)
                _tag('${data.cargaHoraria}h'),
              if (data.possuiCertificado) _tag('Certificado'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColor.pantone348C.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextAppComponent(
        value: label,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppColor.pantone348C,
      ),
    );
  }
}
