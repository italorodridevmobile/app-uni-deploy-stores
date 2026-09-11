import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../routers/app_routers.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/tab_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../mentalmed/view/intro_mentalmed.dart';
import '../../menu/view/menu_collaborator.dart';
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

  buildSectionMenu(BuildContext context) {
    return Column(
      children: [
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
      ],
    );
  }

  Widget buildSectionMentalMed(BuildContext context) {
    ValueNotifier<bool> showMoreInfo = ValueNotifier(false);
    return ValueListenableBuilder(
      valueListenable: showMoreInfo,
      builder: (context, value, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: InkWell(
            borderRadius: BorderRadius.all(Radius.circular(24)),
            onTap: () {
              showMoreInfo.value = !showMoreInfo.value;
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
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/logo_mentalmed.png',
                              width: 120,
                            ),
                            SizedBox(width: 8),
                            TextAppComponent(
                              value: "Serviços \nMentalmed",
                              color: AppColor.pantone7722C,
                              fontWeight: FontWeight.w800,
                              fontSize: 22,
                              fontFamily: AppFont.UnimedSlab,
                            ),
                          ],
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextAppComponent(
                              value: value == false
                                  ? "Ver mais detalhes"
                                  : 'Ver menos detalhes',
                              color: AppColor.pantone348C,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              fontFamily: AppFont.UnimedSlab,
                            ),
                          ],
                        ),
                        AnimatedContainer(
                          height: value == false ? 0 : 140,
                          duration: Duration(milliseconds: 500),
                          child: Padding(
                            padding: EdgeInsetsGeometry.only(
                              left: 2,
                              right: 2,
                              top: 5,
                              bottom: 5,
                            ),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 10,
                                children: [
                                  Divider(color: AppColor.pantone348C),
                                  SizedBox(height: 8),
                                  TextAppComponent(
                                    value:
                                        "Escolha um de nossos serviços e agende com nossa equipe.",
                                    color: AppColor.pantone7722C,
                                    fontSize: 14,
                                    fontFamily: AppFont.UnimedSans,
                                  ),
                                  SizedBox(height: 8),
                                  Obx(() {
                                    bool isVisible =
                                        controller.isVisibleMentalmed.value;
                                    return SizedBox(
                                      height: 42,
                                      child: ButtonAppComponent(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        label: isVisible == false
                                            ? "Quero conhecer"
                                            : 'Acessar',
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
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildSectionPostoOpcao(BuildContext context) {
    ValueNotifier<bool> showMoreInfo = ValueNotifier(false);
    return ValueListenableBuilder(
      valueListenable: showMoreInfo,
      builder: (context, value, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: InkWell(
            borderRadius: BorderRadius.all(Radius.circular(24)),
            onTap: () {
              showMoreInfo.value = !showMoreInfo.value;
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
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                'assets/images/posto_opcao.jpg',
                                width: 65,
                              ),
                            ),
                            SizedBox(width: 8),
                            TextAppComponent(
                              value: "Desconto no \nPosto Opção",
                              color: AppColor.pantone7722C,
                              fontWeight: FontWeight.w800,
                              fontSize: 22,
                              fontFamily: AppFont.UnimedSlab,
                            ),
                          ],
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextAppComponent(
                              value: value == false
                                  ? "Ver mais detalhes"
                                  : 'Ver menos detalhes',
                              color: AppColor.pantone348C,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              fontFamily: AppFont.UnimedSlab,
                            ),
                          ],
                        ),
                        AnimatedContainer(
                          height: value == false ? 0 : 420,
                          duration: Duration(milliseconds: 500),
                          child: Padding(
                            padding: EdgeInsetsGeometry.only(
                              left: 2,
                              right: 2,
                              top: 0,
                              bottom: 5,
                            ),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 10,
                                children: [
                                  Divider(color: AppColor.pantone348C),
                                  ButtonAppComponent(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    label: 'Apresentar identificação',
                                    onPressed: () {
                                      Get.toNamed(RoutesApp.MEUS_DADOS);
                                    },
                                  ),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      'assets/images/posto_opcao_torre.jpg',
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        ButtonAppComponent(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                          label: 'Baixar aplicativo',
                                          onPressed: () {
                                            openLinkPostoOpcao();
                                          },
                                        ),
                                        ButtonAppComponent(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                          label: 'Ver tutorial',
                                          onPressed: () {
                                            openTutorialPostoOpcao();
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildSectionRedMed(BuildContext context) {
    ValueNotifier<bool> showMoreInfo = ValueNotifier(false);
    return ValueListenableBuilder(
      valueListenable: showMoreInfo,
      builder: (context, value, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: InkWell(
            borderRadius: BorderRadius.all(Radius.circular(24)),
            onTap: () {
              showMoreInfo.value = !showMoreInfo.value;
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
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/rede_med_logo.png',
                              width: 65,
                            ),
                            SizedBox(width: 8),
                            TextAppComponent(
                              value: "Medicamentos \nmais Baratos",
                              color: AppColor.pantone7722C,
                              fontWeight: FontWeight.w800,
                              fontSize: 22,
                              fontFamily: AppFont.UnimedSlab,
                            ),
                          ],
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextAppComponent(
                              value: value == false
                                  ? "Ver mais detalhes"
                                  : 'Ver menos detalhes',
                              color: AppColor.pantone348C,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              fontFamily: AppFont.UnimedSlab,
                            ),
                          ],
                        ),
                        AnimatedContainer(
                          height: value == false ? 0 : 420,
                          duration: Duration(milliseconds: 500),
                          child: Padding(
                            padding: EdgeInsetsGeometry.only(
                              left: 2,
                              right: 2,
                              top: 5,
                              bottom: 5,
                            ),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 10,
                                children: [
                                  Divider(color: AppColor.pantone348C),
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
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      label: 'Ver farmácias',
                                      onPressed: () {
                                        openLinkRedeMed();
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildSection({required String title, required itemsMenu}) {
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
        Padding(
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
