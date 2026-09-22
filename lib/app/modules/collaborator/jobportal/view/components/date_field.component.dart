import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../../../utils/extensions/date_time_extensions.dart';

/// Campo de seleção de data usado nos formulários do Portal de Carreira.
///
/// O tema global do app (`app_theme.dart`) define um `colorScheme` invertido
/// (`primary` = branco), o que deixa o `showDatePicker` nativo do Flutter
/// praticamente inutilizável (indicador do dia selecionado fica branco sobre
/// fundo branco). Este componente força um `colorScheme` local com contraste
/// adequado só para o diálogo do calendário, sem alterar o tema global.
class DateFieldComponent extends StatelessWidget {
  final String label;
  final DateTime? date;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onPicked;
  final bool enabled;

  DateFieldComponent({
    super.key,
    required this.label,
    required this.date,
    required this.onPicked,
    DateTime? firstDate,
    DateTime? lastDate,
    this.enabled = true,
  }) : firstDate = firstDate ?? DateTime(1970),
       lastDate = lastDate ?? DateTime(2100);

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date ?? DateTime.now(),
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: label,
      cancelText: 'Cancelar',
      confirmText: 'Selecionar',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColor.pantone348C,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColor.pantone7722C,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColor.pantone348C,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextAppComponent(
          value: label,
          fontWeight: FontWeight.w700,
          fontFamily: AppFont.UnimedSans,
          color: AppColor.pantone7722C,
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: enabled ? () => _pick(context) : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColor.neutral2),
              color: enabled ? Colors.white : AppColor.neutral4,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextAppComponent(
                  value: date != null ? date!.formatDatePT() : 'Selecionar',
                  fontSize: 13,
                  color: date != null
                      ? AppColor.pantone7722C
                      : Colors.black.withAlpha(80),
                ),
                Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: enabled ? AppColor.pantone348C : AppColor.neutral2,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
