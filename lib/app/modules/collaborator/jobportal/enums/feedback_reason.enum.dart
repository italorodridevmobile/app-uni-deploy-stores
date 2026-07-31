enum FeedbackReasonEnum {
  experienciaInsuficiente(
    'EXPERIENCIA_INSUFICIENTE',
    'Experiência específica insuficiente',
  ),
  formacaoNecessaria('FORMACAO_NECESSARIA', 'Formação necessária'),
  outroCandidatoAderente(
    'OUTRO_CANDIDATO_ADERENTE',
    'Outro candidato apresentou maior aderência',
  ),
  vagaCancelada('VAGA_CANCELADA', 'Vaga cancelada'),
  outro('OUTRO', 'Outro');

  final String key;
  final String label;

  const FeedbackReasonEnum(this.key, this.label);

  static FeedbackReasonEnum fromKey(String key) => FeedbackReasonEnum.values
      .firstWhere((e) => e.key == key, orElse: () => FeedbackReasonEnum.outro);
}
