import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/data/models/collaborator/exam.model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';

import '../../../../../config/colors/colors.dart';

class CardItemDetailExamsComponent extends StatefulWidget {
  final ExamModel data;

  const CardItemDetailExamsComponent({super.key, required this.data});

  @override
  State<CardItemDetailExamsComponent> createState() =>
      _CardItemDetailExamsComponentState();
}

class _CardItemDetailExamsComponentState
    extends State<CardItemDetailExamsComponent> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20),
      child: Card(
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColor.medium)),
          ),

          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Nome
                    TextComponent(
                      value: widget.data.tipoExame ?? '',
                      fontWeight: FontWeight.bold,
                      color: AppColor.pantone7722C,
                      fontFamily: AppFont.UnimedSlab,
                      fontSize: 16,
                    ),

                    const SizedBox(height: 6),
                    Container(
                      decoration: BoxDecoration(
                        color: getColorCard(widget.data.statusVencimento),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Padding(
                        padding: EdgeInsetsGeometry.only(
                          left: 5,
                          right: 5,
                          top: 2,
                          bottom: 2,
                        ),
                        child: TextComponent(
                          value: widget.data.statusVencimento ?? 'Aguardando',
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),

                    /// Próximo período
                    TextComponent(
                      value:
                          'Data do próximo exame: ${widget.data.proximoPeriodo}',
                      color: AppColor.pantone7722C,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),

                    /// Médico responsável
                    if (widget.data.medicoResponsavel != null &&
                        widget.data.medicoResponsavel!.isNotEmpty)
                      TextComponent(
                        value: "MÉDICO: ${widget.data.medicoResponsavel ?? ''}",
                        color: AppColor.neutral1,
                        fontWeight: FontWeight.w400,
                        fontSize: 12,
                      ),

                    /// Posto de trabalho
                    if (widget.data.postoTrabalho != null &&
                        widget.data.postoTrabalho!.isNotEmpty)
                      TextComponent(
                        value: "LOCAL: ${widget.data.postoTrabalho ?? ''}",
                        color: AppColor.neutral1,
                        fontWeight: FontWeight.w400,
                        fontSize: 12,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  getColorCard(status) {
    Color color = AppColor.neutral2;
    switch (status) {
      case 'Vencido':
        color = AppColor.danger;
        break;
      case 'Atenção':
        color = AppColor.warning;
        break;
      case 'Atualizado':
        color = AppColor.success;
        break;
      case 'Não se aplica':
        color = AppColor.neutral2;
        break;
    }
    return color;
  }
}
