import 'dart:io';

import 'package:app_colabora_unimedjp/app/data/models/collaborator/collaborator_birthday.model.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/home/view/components/card_happy_birthday.component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../routers/app_routers.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/maps_view.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/tab_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../mentalmed/view/intro_mentalmed.dart';
import '../../menu/view/menu_collaborator.dart';
import '../../quiz_game/view/components/owl_speech.component.dart';
import '../../quiz_game/view/components/quiz_colors.dart';
import '../controller/home_collaborator.controller.dart';
import '../controller/routes_menu.dart';
import 'components/list_menu_home.component.dart';
import 'components/toolbar_home.component.dart';

class HomeCollaboratorPage extends GetView<HomeCollaboratorController> {
  ConfigService configService = Get.find<ConfigService>();

  HomeCollaboratorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return LoadingOverlay(
        color: Colors.black.withAlpha(40),
        isLoading: configService.isLoading,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ToolbarHomeComponent(
                    onPressedMenu: () {
                      toScreenMenu(context);
                    },
                    onPressedCheckIn: () {
                      Get.toNamed(RoutesApp.CHECKIN);
                    },
                  ),
                  SizedBox(height: 8),
                  TabsAppComponent(
                    fontSize: 16,
                    titlesTabs: ['Início', 'Colaborador'],
                    contentTabs: [
                      buildSectionMenu(context),
                      buildSectionServices(context),
                    ],
                    onChangeIndex: (index) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  buildHappyBirthDay(BuildContext context) {
    return ValueListenableBuilder<List<CollaboratorBirthDayModel>>(
      valueListenable: controller.listCollaboratorsBirthDay,
      builder: (context, list, child) {
        if (list.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          children: [
            SizedBox(
              height: 115,
              child: Row(
                children: [
                  Padding(
                    padding: EdgeInsetsGeometry.only(left: 32),
                    child: TextAppComponent(
                      value: 'Aniversariantes do dia',
                      fontWeight: FontWeight.w600,
                      fontFamily: AppFont.UnimedSlab,
                      color: AppColor.pantone7722C,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8),
            ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: list.length,
              separatorBuilder: (context, index) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final data = list[index];

                return CardHappyBirthdayComponent(data: data);
              },
            ),
          ],
        );
      },
    );
  }

  buildSectionMenu(BuildContext context) {
    return Column(
      children: [
        cardGame(),
        Padding(
          padding: EdgeInsets.only(left: 30, right: 30, top: 10),
          child: AnimatedCardsListHome(
            controller: controller,
            itemsMenu: RoutesMenu.itemsMenu,
          ),
        ),
      ],
    );
  }

  Widget cardGame() {
    return Container(
      margin: EdgeInsets.only(left: 30, right: 30),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [QuizColors.primary, QuizColors.primaryShadow],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        onTap: () {
          Get.toNamed(RoutesApp.QUIZ_GAME);
        },
        child: Row(
          children: [
            OwlComponent(size: 84, animation: 'medical_anim.json'),
            const SizedBox(width: 4),
            Expanded(
              child: Padding(
                padding: EdgeInsetsGeometry.all(4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextAppComponent(
                      value: 'Aprenda com Quizzes',
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.gamepad,
                          color: QuizColors.gold,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: TextAppComponent(
                            value:
                                'Acesse nossos quizzes para aprimorar seu conhecimento.',
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        TextAppComponent(
                          value: 'Acessar',
                          color: AppColor.pantone382C,
                          fontSize: 18,
                          fontFamily: AppFont.UnimedSlab,
                          fontWeight: FontWeight.w600,
                        ),
                        Padding(
                          padding: EdgeInsetsGeometry.only(top: 2),
                          child: Icon(
                            Icons.arrow_forward_ios,
                            color: AppColor.pantone382C,
                            size: 15,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  buildSectionServices(BuildContext context) {
    return Column(
      children: [
        buildSection(
          title: 'Fique por dentro',
          itemsMenu: RoutesMenu.fiquePorDentro,
        ),
        buildSection(
          title: 'Benefícios e Convênios',
          itemsMenu: RoutesMenu.beneficiosConvenios,
        ),
        buildSectionPostoOpcao(context),
        SizedBox(height: 20),
        buildSectionMentalMed(context),
        SizedBox(height: 20),
        buildSectionRedMed(context),
        buildSection(
          title: 'Meu RH',
          itemsMenu: Platform.isAndroid
              ? RoutesMenu.meuRHAndroid
              : RoutesMenu.meuRHIos,
        ),
        buildSection(
          title: 'Piscologia do Trabalho',
          itemsMenu: RoutesMenu.pscicologiaDoTrabalho,
        ),
        buildSection(
          title: 'Medicina Ocupacional',
          itemsMenu: RoutesMenu.medicinaOcupacional,
        ),
        buildSection(
          title: 'Compliance e Governança',
          itemsMenu: RoutesMenu.complianceGovernanca,
        ),
        SizedBox(height: 16),
        buildExpandedUnits(context),
        buildExpandedLinks(context),
      ],
    );
  }

  Widget buildExpandedUnits(BuildContext context) {
    return Padding(
      padding: EdgeInsetsGeometry.all(2),
      child: Column(
        children: [
          Card(
            elevation: 0,
            margin: const EdgeInsets.symmetric(vertical: 4),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              iconColor: AppColor.pantone348C,
              collapsedIconColor: AppColor.pantone348C,
              initiallyExpanded: false,
              leading: const Icon(
                Icons.location_on_outlined,
                color: AppColor.pantone348C,
              ),
              title: TextAppComponent(
                value: 'Nossas Unidades',
                fontWeight: FontWeight.w600,
                fontFamily: AppFont.UnimedSlab,
                color: AppColor.pantone7722C,
                fontSize: 18,
              ),
              subtitle: TextAppComponent(
                value: 'Veja como chegar nas nossas unidades',
                fontWeight: FontWeight.w600,
                color: AppColor.neutral2,
                fontSize: 14,
              ),
              children: [
                buildSectionMaps(
                  context,
                  'Unimed JP | Sede',
                  -7.122350363084891,
                  -34.86734098429644,
                ),
                buildSectionMaps(
                  context,
                  'Saúde Ocupacional | SOU',
                  -7.1225691779071205,
                  -34.867464554050436,
                ),
                buildSectionMaps(
                  context,
                  'Hospital | HAUW',
                  -7.129518288476849,
                  -34.85782367949644,
                ),
                buildSectionMaps(
                  context,
                  'Hospital Pediátrico',
                  -7.129128914465781,
                  -34.85855426988693,
                ),
                buildSectionMaps(
                  context,
                  'Hospital Medical',
                  -7.122268224487126,
                  -34.85971137588207,
                ),
                buildSectionMaps(
                  context,
                  'Centro Médico Pediátrico Bessa',
                  -7.086329179122509,
                  -34.83461372211016,
                ),
                buildSectionMaps(
                  context,
                  'Centro Médico Unimed Zona Sul',
                  -7.151473640238302,
                  -34.83907530420762,
                ),
                buildSectionMaps(
                  context,
                  'Clínica Unintegra - Torre',
                  -7.151473640238302,
                  -34.83907530420762,
                ),
                buildSectionMaps(
                  context,
                  'Unimed Federação Paraiba',
                  -7.123017195319744,
                  -34.86801130616878,
                ),
                buildSectionMaps(
                  context,
                  'Unimed Dia a Dia',
                  -7.122742853944944,
                  -34.86922868157436,
                ),
                buildSectionMaps(
                  context,
                  'Unimed | Unidade de Oncologia',
                  -7.129814130300561,
                  -34.85773878931497,
                ),
                buildSectionMaps(
                  context,
                  'Unimed Guarabira',
                  -6.851990385688513,
                  -35.489513911742016,
                ),
                buildSectionMaps(
                  context,
                  'Espaço Vida',
                  -7.122742853944944,
                  -34.86922868157436,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildExpandedLinks(BuildContext context) {
    return Padding(
      padding: EdgeInsetsGeometry.all(2),
      child: Column(
        children: [
          Card(
            elevation: 0,
            margin: const EdgeInsets.symmetric(vertical: 4),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              iconColor: AppColor.pantone348C,
              collapsedIconColor: AppColor.pantone348C,
              initiallyExpanded: false,
              leading: const Icon(
                Icons.link_outlined,
                color: AppColor.pantone348C,
              ),
              title: TextAppComponent(
                value: 'Links Úteis',
                fontWeight: FontWeight.w600,
                fontFamily: AppFont.UnimedSlab,
                color: AppColor.pantone7722C,
                fontSize: 18,
              ),
              subtitle: TextAppComponent(
                value: 'Acesso rápido a links importantes',
                fontWeight: FontWeight.w600,
                color: AppColor.neutral2,
                fontSize: 14,
              ),
              children: [
                buildSectionLink(
                  context,
                  'Portal Unimed JP',
                  'https://www.unimedjp.com.br',
                ),
                buildSectionLink(
                  context,
                  'Faculdade Unimed',
                  'https://www.faculdadeunimed.edu.br',
                ),
                buildSectionLink(
                  context,
                  'Unimed Corretora',
                  'https://www.corretoraunimed.com.br',
                ),
                buildSectionLink(
                  context,
                  'Unimed Paraíba',
                  'https://unimedpb.com.br',
                ),
                buildSectionLink(
                  context,
                  'Unimed Brasil',
                  'https://www.unimed.coop.br/site',
                ),
                buildSectionLink(
                  context,
                  'Uniodonto',
                  'https://www.uniodontojp.com.br',
                ),
                buildSectionLink(
                  context,
                  'Sicredi',
                  'https://www.sicredi.com.br/coop/evolucao',
                ),
                buildSectionLink(
                  context,
                  'VR Benefícios',
                  'https://www.vr.com.br',
                ),
                SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSectionLink(BuildContext context, String title, String url) {
    return Container(
      margin: EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: InkWell(
          borderRadius: BorderRadius.all(Radius.circular(24)),
          onTap: () {
            openLink(url);
          },
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(24)),
                  color: AppColor.pantone348C.withAlpha(20),
                ),
                child: Padding(
                  padding: EdgeInsetsGeometry.only(
                    left: 2,
                    right: 2,
                    top: 5,
                    bottom: 5,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 1,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextAppComponent(
                            value: title,
                            color: AppColor.pantone7722C,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            fontFamily: AppFont.UnimedSlab,
                          ),
                          Padding(
                            padding: EdgeInsetsGeometry.only(top: 16),
                            child: Icon(
                              Icons.arrow_forward_ios_outlined,
                              color: AppColor.neutral2,
                              size: 14,
                            ),
                          ),
                        ],
                      ),

                      Row(
                        children: [
                          TextAppComponent(
                            value: 'Acessar',
                            color: AppColor.pantone348C,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            fontFamily: AppFont.UnimedSlab,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSectionMaps(
    BuildContext context,
    String title,
    double lat,
    double lng,
  ) {
    return Container(
      margin: EdgeInsets.only(top: 8, bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: InkWell(
          borderRadius: BorderRadius.all(Radius.circular(24)),
          onTap: () {
            bottomSheetMaps(context, title, lat, lng);
          },
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(24)),
                  color: AppColor.pantone348C.withAlpha(20),
                ),
                child: Padding(
                  padding: EdgeInsetsGeometry.only(
                    left: 2,
                    right: 2,
                    top: 5,
                    bottom: 5,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 1,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextAppComponent(
                            value: title,
                            color: AppColor.pantone7722C,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            fontFamily: AppFont.UnimedSlab,
                          ),
                          Padding(
                            padding: EdgeInsetsGeometry.only(top: 16),
                            child: Icon(
                              Icons.arrow_forward_ios_outlined,
                              color: AppColor.neutral2,
                              size: 14,
                            ),
                          ),
                        ],
                      ),

                      Row(
                        children: [
                          TextAppComponent(
                            value: 'Ver como chegar',
                            color: AppColor.pantone348C,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            fontFamily: AppFont.UnimedSlab,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bottomSheetMaps(BuildContext context, String title, double lat, double lng) {
    showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: false,
      backgroundColor: AppColor.neutral5,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: SizedBox(
            height: 800,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextComponent(
                      value: 'Como chegar?',
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: AppColor.pantone348C,
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      icon: Icon(
                        Icons.close_outlined,
                        color: AppColor.neutral1,
                      ),
                    ),
                  ],
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextAppComponent(
                      value: title,
                      color: AppColor.pantone7722C,
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      fontFamily: AppFont.UnimedSlab,
                    ),
                    SizedBox(width: 8),
                    MapsViewComponents(
                      initialCenter: LatLng(lat, lng),
                      initialZoom: 15,
                      height: 300,
                      markers: [LatLng(lat, lng)],
                    ),
                  ],
                ),
                SizedBox(height: 8),
                TextAppComponent(
                  value:
                      "Não solicite transporte sem a autorização prévia do seu gestor. A Unimed JP não se responsabiliza por deslocamentos realizados sem a devida autorização e comunicação prévia.",
                  color: AppColor.pantone7722C,
                  fontSize: 14,
                  fontFamily: AppFont.UnimedSans,
                ),
                SizedBox(height: 8),
                SizedBox(
                  height: 42,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ButtonAppComponent(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        label: 'Ver rota no maps',
                        onPressed: () {
                          openLinkRouterMaps(lat: lat, lng: lng);
                        },
                      ),
                      ButtonAppComponent(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        label: 'Ver rota no Uber',
                        onPressed: () {
                          openUber(lat: lat, lng: lng);
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 100),
                Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildSectionMentalMed(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: InkWell(
        borderRadius: BorderRadius.all(Radius.circular(24)),
        onTap: () {
          bottomSheetMentalMed(context);
        },
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 26),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(24)),
                color: AppColor.pantone348C.withAlpha(20),
              ),
              child: Padding(
                padding: EdgeInsetsGeometry.only(
                  left: 2,
                  right: 2,
                  top: 5,
                  bottom: 5,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextAppComponent(
                          value: "Serviços \nMentalmed",
                          color: AppColor.pantone7722C,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                          fontFamily: AppFont.UnimedSlab,
                        ),
                        SizedBox(width: 8),
                        Image.asset(
                          'assets/images/logo_mentalmed.png',
                          width: 120,
                        ),
                      ],
                    ),

                    Row(
                      children: [
                        TextAppComponent(
                          value: 'Ver mais detalhes',
                          color: AppColor.pantone348C,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          fontFamily: AppFont.UnimedSlab,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bottomSheetMentalMed(BuildContext context) {
    showModalBottomSheet<int>(
      context: context,
      isScrollControlled: false,
      useSafeArea: false,
      backgroundColor: AppColor.neutral5,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextComponent(
                  value: 'Detalhes',
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: AppColor.pantone348C,
                ),
                IconButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: Icon(Icons.close_outlined, color: AppColor.neutral1),
                ),
              ],
            ),
            Divider(color: AppColor.neutral3, height: 0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextAppComponent(
                  value: "Serviços \nMentalmed",
                  color: AppColor.pantone7722C,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  fontFamily: AppFont.UnimedSlab,
                ),
                SizedBox(width: 8),
                Image.asset('assets/images/logo_mentalmed.png', width: 120),
              ],
            ),
            SizedBox(height: 8),
            TextAppComponent(
              value: "Escolha um de nossos serviços e agende com nossa equipe.",
              color: AppColor.pantone7722C,
              fontSize: 14,
              fontFamily: AppFont.UnimedSans,
            ),
            SizedBox(height: 8),
            Obx(() {
              bool isVisible = controller.isVisibleMentalmed.value;
              return SizedBox(
                height: 42,
                child: ButtonAppComponent(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  label: isVisible == false ? "Quero conhecer" : 'Acessar',
                  onPressed: () {
                    if (isVisible == true) {
                      Get.toNamed(RoutesApp.MENTALMED);
                    } else {
                      toScreenIntroMentalMed(context);
                    }
                  },
                ),
              );
            }),
            SizedBox(height: 100),
            Spacer(),
          ],
        ),
      ),
    );
  }

  Widget buildSectionPostoOpcao(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: InkWell(
        borderRadius: BorderRadius.all(Radius.circular(24)),
        onTap: () {
          bottomSheetPostoOpcao(context);
        },
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 26),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(24)),
                color: AppColor.pantone348C.withAlpha(20),
              ),
              child: Padding(
                padding: EdgeInsetsGeometry.only(
                  left: 2,
                  right: 2,
                  top: 5,
                  bottom: 5,
                ),
                child: Column(
                  spacing: 10,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(height: 8),
                        TextAppComponent(
                          value: "Desconto no \nPosto Opção",
                          color: AppColor.pantone7722C,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                          fontFamily: AppFont.UnimedSlab,
                        ),
                        SizedBox(width: 100),
                        Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              'assets/images/posto_opcao.jpg',
                              width: 65,
                            ),
                          ),
                        ),
                      ],
                    ),

                    Row(
                      children: [
                        TextAppComponent(
                          value: "Ver mais detalhes",
                          color: AppColor.pantone348C,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          fontFamily: AppFont.UnimedSlab,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bottomSheetPostoOpcao(BuildContext context) {
    showModalBottomSheet<int>(
      context: context,
      isScrollControlled: false,
      useSafeArea: false,
      backgroundColor: AppColor.neutral5,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextComponent(
                    value: 'Detalhes',
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: AppColor.pantone348C,
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: Icon(Icons.close_outlined, color: AppColor.neutral1),
                  ),
                ],
              ),
              Divider(color: AppColor.neutral3, height: 0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextAppComponent(
                    value: "Desconto no \nPosto Opção",
                    color: AppColor.pantone7722C,
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    fontFamily: AppFont.UnimedSlab,
                  ),
                  SizedBox(width: 100),
                  Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/images/posto_opcao.jpg',
                        width: 65,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              ButtonAppComponent(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                label: 'Apresentar identificação',
                onPressed: () {
                  Get.toNamed(RoutesApp.MEUS_DADOS);
                },
              ),
              SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/posto_opcao_torre.png',
                  width: 250,
                ),
              ),
              TextAppComponent(
                value:
                    'A Unimed João Pessoa fimou mais uma parceria para beneficiar os colaboradores e médicos cooperados com descontos exclusivos. Desta vez, é a rede de postos Opção, que está garantindo R\$ 0,20 de desconto por litro, e você ainda acumula pontos para aproveitar outras vantagens.',
                color: AppColor.pantone7722C,
                fontSize: 14,
                fontFamily: AppFont.UnimedSans,
              ),
              TextAppComponent(
                value: 'Como aproveitar',
                color: AppColor.pantone348C,
                fontWeight: FontWeight.w800,
                fontSize: 14,
                fontFamily: AppFont.UnimedSlab,
              ),
              TextAppComponent(
                value:
                    'Na hora de abastecer, basta utilizar o aplicativo +Opção para ler o QR Code e realizar o pagamento já com o desconto aplicado. Para aproveitar ainda mais os benefícios da parceria, você pode escanear o QR Code da nota fiscal no próprio aplicativo do posto e juntar pontos para aproveitar ofertas de outros parceiros da rede Opção. \nO colaborador ou cooperado pode obter o desconto em até oito abastecimentos por mês, sendo no máximo duas vezes por semana e uma vez ao dia. O pagamento pode ser feito em dinheiro, Pix, débito ou crédito. \nNão há quantidade mínima de combustível para abastecer. Além disso, o desconto é válido em qualquer posto da rede Opção localizado na Paraíba e em Pernambuco.',
                color: AppColor.pantone7722C,
                fontSize: 14,
                fontFamily: AppFont.UnimedSans,
              ),
              TextAppComponent(
                value: 'Como ter acesso',
                color: AppColor.pantone348C,
                fontWeight: FontWeight.w800,
                fontSize: 14,
                fontFamily: AppFont.UnimedSlab,
              ),
              TextAppComponent(
                value:
                    'Para acessar a oferta exclusiva da Unimed JP é simples. Basta fazer o download do aplicativo + Opção, disponível na Play Store (para celulares com sistema Android) e na Apple Store (iOS), e, na sequência, fazer o cadastro, sem esquecer de informar o CPF, e-mail, data de nascimento e telefone.',
                color: AppColor.pantone7722C,
                fontSize: 14,
                fontFamily: AppFont.UnimedSans,
              ),
              SizedBox(height: 8),
              SizedBox(
                height: 42,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ButtonAppComponent(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      label: 'Baixar aplicativo',
                      onPressed: () {
                        openLinkPostoOpcao();
                      },
                    ),
                    ButtonAppComponent(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      label: 'Ver tutorial',
                      onPressed: () {
                        openTutorialPostoOpcao();
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSectionRedMed(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: InkWell(
        borderRadius: BorderRadius.all(Radius.circular(24)),
        onTap: () {
          bottomSheetRedMed(context);
        },
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 26),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(24)),
                color: AppColor.pantone348C.withAlpha(20),
              ),
              child: Padding(
                padding: EdgeInsetsGeometry.only(
                  left: 2,
                  right: 2,
                  top: 5,
                  bottom: 5,
                ),
                child: Column(
                  spacing: 10,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextAppComponent(
                          value: "Medicamentos \nmais Baratos",
                          color: AppColor.pantone7722C,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                          fontFamily: AppFont.UnimedSlab,
                        ),
                        SizedBox(width: 8),
                        Image.asset(
                          'assets/images/rede_med_logo.png',
                          width: 65,
                        ),
                      ],
                    ),

                    Row(
                      children: [
                        TextAppComponent(
                          value: "Ver mais detalhes",
                          color: AppColor.pantone348C,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          fontFamily: AppFont.UnimedSlab,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bottomSheetRedMed(BuildContext context) {
    showModalBottomSheet<int>(
      context: context,
      isScrollControlled: false,
      useSafeArea: false,
      backgroundColor: AppColor.neutral5,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextComponent(
                    value: 'Detalhes',
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: AppColor.pantone348C,
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: Icon(Icons.close_outlined, color: AppColor.neutral1),
                  ),
                ],
              ),
              Divider(color: AppColor.neutral3, height: 0),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextAppComponent(
                    value: "Medicamentos \nmais Baratos",
                    color: AppColor.pantone7722C,
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    fontFamily: AppFont.UnimedSlab,
                  ),
                  SizedBox(width: 8),
                  Image.asset('assets/images/rede_med_logo.png', width: 65),
                ],
              ),
              SizedBox(height: 8),
              TextAppComponent(
                value:
                    "Além de oferecer plano de saúde, a Unimed João Pessoa mantém uma parceria com a farmácias RedeMed, que oferece condições especiais para os colaboradores na aquisição de medicamentos.",
                color: AppColor.pantone7722C,
                fontSize: 14,
                fontFamily: AppFont.UnimedSans,
              ),
              SizedBox(height: 8),
              TextAppComponent(
                value: 'Como solicitar',
                color: AppColor.pantone348C,
                fontWeight: FontWeight.w800,
                fontSize: 14,
                fontFamily: AppFont.UnimedSlab,
              ),
              TextAppComponent(
                value:
                    'O valor pode ser dividido em até três vezes e descontado em folha. Para ter acesso ao benefício, o colaborador deve apresentar nas farmácias conveniadas o cartão da RedeMed. Quem não tiver o cartão deve solicitar ao Departamento de  Gestão de Pessoas, onde também é possível obter mais detalhes sobre o benefício.',
                color: AppColor.pantone7722C,
                fontSize: 14,
                fontFamily: AppFont.UnimedSans,
              ),
              SizedBox(height: 8),
              SizedBox(
                height: 42,
                child: ButtonAppComponent(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  label: 'Ver farmácias',
                  onPressed: () {
                    openLinkRedeMed();
                  },
                ),
              ),
              SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSection({
    required String title,
    required List<CardModel> itemsMenu,
  }) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(left: 30, right: 30, top: 10),
          child: Row(
            children: [
              TextAppComponent(
                value: title,
                fontWeight: FontWeight.w600,
                fontFamily: AppFont.UnimedSlab,
                color: AppColor.pantone7722C,
                fontSize: 18,
              ),
            ],
          ),
        ),
        itemsMenu.isEmpty
            ? Container(padding: EdgeInsets.only(bottom: 8))
            : Padding(
                padding: EdgeInsets.only(left: 30, right: 30, top: 10),
                child: AnimatedCardsListHome(
                  controller: controller,
                  itemsMenu: itemsMenu,
                ),
              ),
      ],
    );
  }

  void toScreenIntroMentalMed(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => IntroSlideMentalMedModal()),
    );
  }

  void toScreenMenu(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MenuCollaboratorPage()),
    );
  }

  Future<void> openLinkRouterMaps({
    required double lat,
    required double lng,
  }) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=$lat,$lng'
      '&travelmode=driving',
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> openUber({required double lat, required double lng}) async {
    final url = Uri.parse(
      'uber://?action=setPickup'
      '&pickup=my_location'
      '&dropoff[latitude]=$lat'
      '&dropoff[longitude]=$lng'
      '&dropoff[nickname]=Destino',
    );

    final fallbackUrl = Uri.parse(
      'https://m.uber.com/ul/?action=setPickup'
      '&pickup=my_location'
      '&dropoff[latitude]=$lat'
      '&dropoff[longitude]=$lng'
      '&dropoff[nickname]=Destino',
    );

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(fallbackUrl, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      await launchUrl(fallbackUrl, mode: LaunchMode.externalApplication);
    }
  }

  openLinkRedeMed() async {
    final url = 'https://www.google.com/maps/search/?api=1&query=RedeMed';
    await launchUrl(Uri.parse(url));
  }

  openLinkPostoOpcao() async {
    if (Platform.isAndroid) {
      final url =
          'https://play.google.com/store/apps/details?id=ps3.apps.maisopcao';
      await launchUrl(Uri.parse(url));
    } else if (Platform.isIOS) {
      final url = 'https://apps.apple.com/br/app/op%C3%A7%C3%A3o/id1528999208';
      await launchUrl(Uri.parse(url));
    }
  }

  openTutorialPostoOpcao() async {
    final url = 'https://youtu.be/iggW2FraNyk';
    await launchUrl(Uri.parse(url));
  }
}
