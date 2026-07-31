import 'package:app_colabora_unimedjp/app/data/urls/urls.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/home/enums/type_menu_home.enum.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../routers/app_routers.dart';
import '../view/components/list_menu_home.component.dart';

class RoutesMenu {
  static final itemsMenu = [
    CardModel(
      icon: Icons.trending_up_outlined,
      title: 'Minha Carreira',
      subtitle: 'Vagas internas, seu perfil profissional e candidaturas.',
      router: RoutesApp.JOBPORTAL_HOME,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.leaderboard_outlined,
      title: 'Ranking',
      subtitle: 'Acompanhe sua posição no ranking de pontos.',
      router: RoutesApp.RANKING,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.calculate_outlined,
      title: 'Pontuação',
      subtitle: 'Acompanhe o histórico da sua pontuação.',
      router: RoutesApp.PONTOS,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.history,
      title: 'Histórico de check-ins',
      subtitle: 'Consulte os dias em que você realizou seus check-ins.',
      router: RoutesApp.COMPROMETIMENTO,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.card_giftcard,
      title: 'Loja de recompensas',
      subtitle: 'Troque seus pontos por recompensas.',
      router: RoutesApp.RECOMPENSAS,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.emoji_events_outlined,
      title: 'Minhas metas',
      subtitle: 'Alcance metas e acumule pontos.',
      router: RoutesApp.DESAFIO_MENSAL,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.workspace_premium_outlined,
      title: 'Conquistas',
      subtitle: 'Visualize e registre seus certificados.',
      router: RoutesApp.CONQUISTAS,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.lightbulb_outline,
      title: 'Inovação & Você',
      subtitle: 'Compartilhe suas ideias e sugestões.',
      router: RoutesApp.COMPARTILHE_SUA_IDEIA,
      type: TypeHomeEnum.ROUTER,
    ),
  ];

  static final fiquePorDentro = [
    CardModel(
      icon: Icons.calendar_month_outlined,
      title: 'Calendário de eventos',
      subtitle: 'Veja nosso calendário de eventos.',
      router: RoutesApp.CALENDARIO_EVENTOS,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.lightbulb_outline,
      title: 'Projetos',
      subtitle: 'Conheça os projetos da Unimed JP.',
      router: RoutesApp.PROJETOS,
      type: TypeHomeEnum.ROUTER,
    ),
  ];

  static final meuRHAndroid = [
    CardModel(
      icon: Icons.person_outlined,
      title: 'Meus dados',
      subtitle: 'Visualize seus dados.',
      router: RoutesApp.MEUS_DADOS,
      type: TypeHomeEnum.ROUTER
    ),
    CardModel(
      icon: Icons.newspaper_outlined,
      title: 'Tickets',
      subtitle: 'Acompanhe suas solicitações.',
      router: RoutesApp.TICKETS,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.update_outlined,
      title: 'Atualização cadastral',
      subtitle: 'Mantenha seus dados cadastrais atualizados.',
      router: RoutesApp.ATUALIZACAO_CADASTRAL,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.scanner_outlined,
      title: 'Digitalizador de documentos',
      subtitle: 'Use esta ferramenta para escanear e digitalizar documentos.',
      router: RoutesApp.ESCANER_DOCUMENTOS,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.download_outlined,
      title: 'Central de downloads',
      subtitle: 'Formulários, acordos coletivos, cartilhas e manuais.',
      router: RoutesApp.CENTRAL_DOWNLOADS,
      type: TypeHomeEnum.ROUTER
    ),
  ];

  static final meuRHIos = [
    CardModel(
      icon: Icons.person_outlined,
      title: 'Meus dados',
      subtitle: 'Visualize seus dados.',
      router: RoutesApp.MEUS_DADOS,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.newspaper_outlined,
      title: 'Tickets',
      subtitle: 'Acompanhe suas solicitações.',
      router: RoutesApp.TICKETS,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.update_outlined,
      title: 'Atualização cadastral',
      subtitle: 'Mantenha seus dados cadastrais atualizados.',
      router: RoutesApp.ATUALIZACAO_CADASTRAL,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.help_outline,
      title: 'FAQ - Perguntas frequentes',
      subtitle: 'Encontre respostas para as dúvidas mais comuns.',
      router: RoutesApp.FAQ,
      type: TypeHomeEnum.ROUTER,
    ),
  ];

  static final comunicaoMarketing = [
     CardModel(
      icon: Icons.newspaper_outlined,
      title: 'Notícias',
      subtitle: 'Confira as últimas notícias.',
      router: RoutesApp.LISTA_NOTICIAS,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.photo_album_outlined,
      title: 'Galeria de fotos',
      subtitle: 'Confira a nossa galeria de fotos.',
      router: RoutesApp.LISTA_GALERIAS,
      type: TypeHomeEnum.ROUTER,
    ),
  ];

  static final pscicologiaDoTrabalho = [
    CardModel(
      icon: Icons.chat_bubble_outline,
      title: 'Agendar escuta psicológica',
      subtitle: 'Agende uma escuta psicológica qualificada.',
      router: '',
      type: TypeHomeEnum.MENTAL_MED,
    ),
    CardModel(
      icon: Icons.chat_bubble_outline,
      title: 'Solicitar espaço seguro de acolhimento',
      subtitle: 'Solicite um espaço seguro de acolhimento.',
      router: '',
      type: TypeHomeEnum.MENTAL_MED,
    ),
  ];

  static final medicinaOcupacional = [
    CardModel(
      icon: Icons.medical_information_outlined,
      title: 'Exames periodicos',
      subtitle: 'verifique seus exames periodicos.',
      router: RoutesApp.EXAMES,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.medical_information_outlined,
      title: 'Cartão de vacinas',
      subtitle: 'Visualize seu cartão de vacinação.',
      router: RoutesApp.VACINAS,
      type: TypeHomeEnum.ROUTER,
    ),
  ];

  static final beneficiosConvenios = [
    CardModel(
      icon: CupertinoIcons.gift_alt,
      title: 'Meu Uni clube',
      subtitle: 'Conheça os descontos em serviços de parceiros.',
      router: RoutesApp.CLUB,
      type: TypeHomeEnum.ROUTER,
    ),
  ];

  static final complianceGovernanca = [
    CardModel(
      icon: CupertinoIcons.doc,
      title: 'Código de Conduta',
      subtitle: 'Conheça o código de conduta da Unimed JP.',
      router: CODIGO_CONDUTA,
      type: TypeHomeEnum.PDF,
    ),
  ];

  static final cooperados = [
    CardModel(
      icon: Icons.leaderboard_outlined,
      title: 'Ranking',
      subtitle: 'Engajamento dos nossos colaboradores.',
      router: RoutesApp.RANKING,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.calendar_month_outlined,
      title: 'Calendário de eventos',
      subtitle: 'Veja nosso calendário de eventos.',
      router: RoutesApp.CALENDARIO_EVENTOS,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.lightbulb_outline,
      title: 'Projetos',
      subtitle: 'Conheça os projetos da Unimed JP.',
      router: RoutesApp.PROJETOS,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.newspaper_outlined,
      title: 'Notícias',
      subtitle: 'Confira as últimas notícias.',
      router: RoutesApp.LISTA_NOTICIAS,
      type: TypeHomeEnum.ROUTER,
    ),
    CardModel(
      icon: Icons.photo_album_outlined,
      title: 'Galeria de fotos',
      subtitle: 'Confira a nossa galeria de fotos.',
      router: RoutesApp.LISTA_GALERIAS,
      type: TypeHomeEnum.ROUTER,
    ),
  ];
}
