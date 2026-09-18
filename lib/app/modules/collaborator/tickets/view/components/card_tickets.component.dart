import 'package:flutter/material.dart';
import '../../../../../config/colors/colors.dart';
import '../../../../../data/models/auth/ticket.model.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../../../utils/extensions/date_time_extensions.dart';
import '../../../update-profile/enums/status_ticket.enum.dart';

class CardTicketComponent extends StatefulWidget {
  final TicketModel data;

  const CardTicketComponent({super.key, required this.data});

  @override
  State<CardTicketComponent> createState() => _CardTicketComponentState();
}

class _CardTicketComponentState extends State<CardTicketComponent> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20),
      child: Card(
        elevation: 0,
        color: AppColor.highlight6.withAlpha(80),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColor.highlight6.withAlpha(50),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsetsGeometry.only(
                    left: 20,
                    right: 20,
                    top: 10,
                    bottom: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: TextAppComponent(
                          value: 'Ticket #${widget.data.id.toString()}',
                          fontWeight: FontWeight.w800,
                          color: AppColor.pantone7722C,
                          fontSize: 14,
                        ),
                      ),
                      
                      widget.data.status == StatusTicketEnum.ABERTO ? Container(
                        margin: EdgeInsets.all(8),
                        width: 130,
                        decoration: BoxDecoration(
                          color: widget.data.integrationRM == true
                              ? AppColor.pantone382C
                              : AppColor.warning,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: EdgeInsetsGeometry.all(5),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              TextAppComponent(
                                value: widget.data.integrationRM == true
                                    ? 'Aprovado'
                                    : 'Processando',
                                fontWeight: FontWeight.w800,
                                color: widget.data.integrationRM == true
                                    ? AppColor.pantone7722C
                                    : Colors.white,
                                fontSize: 14,
                              ),
                            ],
                          ),
                        ),
                      ) : Container(),
                      Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: AppColor.pantone348C,
                        size: 25,
                      ),
                    ],
                  ),
                ),
              ),
              if (_isExpanded) ...[
                const SizedBox(height: 12),

                Padding(
                  padding: EdgeInsetsGeometry.only(
                    left: 20,
                    right: 20,
                    top: 10,
                    bottom: 20,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextAppComponent(
                        fontWeight: FontWeight.w800,
                        value: 'Solicitação:',
                        color: AppColor.pantone7722C,
                        fontSize: 14,
                      ),
                      TextAppComponent(
                        value: getTypeTicket(widget.data.type.toString()),
                        color: AppColor.neutral1,
                        fontSize: 14,
                      ),
                      TextAppComponent(
                        fontWeight: FontWeight.w600,
                        value:
                            'Solicitado em: ${DateTimeExtensions.formatDate(widget.data.date.toString(), 'dd/MM/yyyy')}',
                        color: AppColor.pantone7722C,
                        fontSize: 14,
                      ),
                      widget.data.integrationRM == false &&
                              widget.data.status != StatusTicketEnum.CANCELADO
                          ? TextAppComponent(
                              value:
                                  'As alterações demoram até uma semana para serem refletidas, é necessário aguardar.',
                              color: AppColor.pantone1585C,
                              fontSize: 12,
                            )
                          : Container(),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  getTypeTicket(String type) {
    String label = 'Outro';
    switch (type) {
      case TypeTicketEnum.FOTO:
        label = 'Solicitação de atualização da foto.';
        break;
      case TypeTicketEnum.TELEFONE:
        label = 'Solicitação de atualização do telefone.';
        break;
      case TypeTicketEnum.ENDERECO:
        label = 'Solicitação de atualização do endereço.';
        break;
    }
    return label;
  }
}
