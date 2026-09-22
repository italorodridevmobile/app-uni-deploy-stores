/// Listas de apoio para os formulários do Portal de Carreira (autocomplete /
/// chips de sugestão).
///
/// `areasInteresse` e `cargosDesejados` são hoje só o **fallback** usado
/// enquanto `JobPortalController.loadInterestOptions()` não retorna (ou se a
/// chamada falhar) — a fonte principal é o catálogo cadastrado no painel
/// admin (`GET /career/interests/options`). `competencias` continua sendo só
/// rótulo de UI, sem equivalente no backend ainda.
abstract class JobPortalSuggestions {
  static const List<String> areasInteresse = [
    'Assistencial',
    'Auditoria',
    'Qualidade',
    'Gestão',
    'Tecnologia',
    'Administrativo',
    'Financeiro',
    'Comercial',
    'Atendimento',
    'Recursos Humanos',
    'Dados',
    'Inovação',
  ];

  static const List<String> cargosDesejados = [
    'Analista de Auditoria',
    'Coordenador de Enfermagem',
    'Analista de Qualidade',
    'Gestor',
    'Desenvolvedor',
    'Analista Administrativo',
  ];

  static const List<String> competencias = [
    'Enfermagem',
    'Auditoria',
    'Gestão hospitalar',
    'Excel',
    'Python',
    'Flutter',
    'Liderança',
    'Gestão de equipes',
    'Comunicação',
    'Atendimento',
    'Gestão de projetos',
  ];
}
