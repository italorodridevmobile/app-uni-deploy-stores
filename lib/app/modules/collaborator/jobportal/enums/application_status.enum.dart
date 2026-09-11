import 'package:flutter/material.dart';

import '../../../../config/colors/colors.dart';

enum ApplicationStatusEnum {
  enviada(0, 'SUBMITTED', 'Candidatura enviada', AppColor.info),
  recebidaRH(1, 'RECEIVED', 'Recebida pelo RH', AppColor.info),
  emAnalise(2, 'UNDER_REVIEW', 'Em análise', AppColor.warning),
  selecionadoProcesso(
    3,
    'SELECTED_FOR_PROCESS',
    'Selecionado para processo',
    AppColor.warning,
  ),
  entrevista(4, 'INTERVIEW', 'Entrevista', AppColor.warning),
  aguardandoResultado(
    5,
    'WAITING_RESULT',
    'Aguardando resultado',
    AppColor.warning,
  ),
  aprovado(6, 'APPROVED', 'Aprovado', AppColor.success),
  naoSelecionado(6, 'NOT_SELECTED', 'Não selecionado', AppColor.danger),
  vagaCancelada(6, 'CANCELLED', 'Vaga cancelada', AppColor.danger);

  /// Ordem cronológica esperada dentro da timeline do processo seletivo.
  final int order;
  final String key;
  final String label;
  final MaterialColor color;

  const ApplicationStatusEnum(this.order, this.key, this.label, this.color);

  bool get isFinal =>
      this == ApplicationStatusEnum.aprovado ||
      this == ApplicationStatusEnum.naoSelecionado ||
      this == ApplicationStatusEnum.vagaCancelada;

  static ApplicationStatusEnum fromKey(String key) =>
      ApplicationStatusEnum.values.firstWhere(
        (e) => e.key == key,
        orElse: () => ApplicationStatusEnum.enviada,
      );
}
