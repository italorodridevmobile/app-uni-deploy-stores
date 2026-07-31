import 'package:flutter/material.dart';

import '../../../../config/colors/colors.dart';

enum ApplicationStatusEnum {
  enviada(0, 'ENVIADA', 'Candidatura enviada', AppColor.info),
  recebidaRH(1, 'RECEBIDA_RH', 'Recebida pelo RH', AppColor.info),
  emAnalise(2, 'EM_ANALISE', 'Em análise', AppColor.warning),
  selecionadoProcesso(
    3,
    'SELECIONADO_PROCESSO',
    'Selecionado para processo',
    AppColor.warning,
  ),
  entrevista(4, 'ENTREVISTA', 'Entrevista', AppColor.warning),
  aguardandoResultado(
    5,
    'AGUARDANDO_RESULTADO',
    'Aguardando resultado',
    AppColor.warning,
  ),
  aprovado(6, 'APROVADO', 'Aprovado', AppColor.success),
  naoSelecionado(6, 'NAO_SELECIONADO', 'Não selecionado', AppColor.danger),
  vagaCancelada(6, 'VAGA_CANCELADA', 'Vaga cancelada', AppColor.danger);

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
