

import '../../../../data/models/collaborator/central_download.model.dart';
import '../../../../data/urls/urls.dart';

class DataCentralDownloads {
  static final formulariosRH = [
    CentralDownloadModel(
      title: 'Autorização de Horas Extras',
      description:
          'PDF para preenchimento do formulário de autorização de horas extras',
      url: AUTORIZACAO_HORAS_EXTRAS,
      isMovie: false,
    ),
    CentralDownloadModel(
      title: 'Autorização de Troca de Plantão',
      description:
          'PDF para preenchimento do formulário de autorização de troca de plantão',
      url: AUTORIZACAO_TROCA_PLANTAO,
      isMovie: false,
    ),
    CentralDownloadModel(
      title: 'Formulário de Alteração de Horário',
      description:
          'PDF para preenchimento do formulário de alteração de horário',
      url: FORMULARIO_ALTERACAO_HORARIO,
      isMovie: false,
    ),
  ];

  static final cartilhas = [
    CentralDownloadModel(
      title: 'Cartilha de Benefícios',
      description: 'Conheça os benefícios da Unimed JP.',
      url: CARTILHA_BENEFICIOS,
      isMovie: false,
    ),
    CentralDownloadModel(
      title: 'Cartilha de Integração',
      description: 'Saiba mais sobre a sua integração.',
      url: CARTILHA_INTEGRACAO,
      isMovie: false,
    ),
    CentralDownloadModel(
      title: 'Cartilha LGPD',
      description: 'Saiba mais sobre a LGPD.',
      url: CARTILHA_LGPD,
      isMovie: false,
    ),
  ];

  static final acordosColetivos = [
    CentralDownloadModel(
      title: 'Enfermeiros',
      description: 'Saiba mais sobre o acordo coletivo.',
      url: ACORDO_COLETIVO_ENFERMEIROS,
      isMovie: false,
    ),
    CentralDownloadModel(
      title: 'Farmacêuticos',
      description: 'Saiba mais sobre o acordo coletivo.',
      url: ACORDO_COLETIVO_FARMACEUTICOS,
      isMovie: false,
    ),
    CentralDownloadModel(
      title: 'Motoristas',
      description: 'Saiba mais sobre o acordo coletivo.',
      url: ACORDO_COLETIVO_MOTORISTAS,
      isMovie: false,
    ),
    CentralDownloadModel(
      title: 'Nutricionistas',
      description: 'Saiba mais sobre o acordo coletivo.',
      url: ACORDO_COLETIVO_NUTRICIONISTAS,
      isMovie: false,
    ),
    CentralDownloadModel(
      title: 'Sindesep',
      description: 'Saiba mais sobre o acordo coletivo.',
      url: ACORDO_COLETIVO_SINDESEP,
      isMovie: false,
    ),
    CentralDownloadModel(
      title: 'Sintracoop',
      description: 'Saiba mais sobre o acordo coletivo.',
      url: ACORDO_COLETIVO_SINTRA,
      isMovie: false,
    ),
  ];

  static final manuais = [
    CentralDownloadModel(
      title: 'Guia para o gestor',
      description: 'boas-vindas aos colaboradores.',
      url: GUIA_GESTORES_BOAS_VINDAS,
      isMovie: false,
    ),
    CentralDownloadModel(
      title: 'Treinamento',
      description: 'Manual do E-mail Corporativo.',
      url: TREINAMENTO_EMAIL_CORPORATIVO,
      isMovie: true,
    ),
  ];
}
