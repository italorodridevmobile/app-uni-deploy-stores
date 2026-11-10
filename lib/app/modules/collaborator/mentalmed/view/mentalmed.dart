import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/collaborator/benefit_mentalmed.model.dart';
import '../../../../data/models/collaborator/media.model.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/carrousel_image_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../menu/view/menu_collaborator.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/mentalmed.controller.dart';
import '../detail-post/view/detail_post.dart';
import 'widgets/list_img_menu.component.dart';
import 'widgets/list_simple_menu_mentalmed.component.dart';

class MentalMedPage extends GetView<MentalMedController> {
  MentalMedPage({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: Size(double.infinity, 0),
          child: ToolbarAppComponent(
            showMenu: false,
            onPressedBack: () {
              Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
            },
            onPressedMenu: () {},
            title: "Mentalmed",
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              buildGallery(),
              Padding(
                padding: EdgeInsetsGeometry.only(left: 30, right: 30, top: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextAppComponent(
                      value: "Serviços Mentalmed",
                      color: AppColor.highlight9,
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      fontFamily: AppFont.UnimedSlab,
                    ),
                    TextAppComponent(
                      value:
                          "Escolha um de nossos benefícios e agende com nossa equipe.",
                      color: AppColor.pantone7722C,
                      fontSize: 16,
                      fontFamily: AppFont.UnimedSans,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsetsGeometry.only(
                  left: 30,
                  right: 30,
                  top: 10,
                  bottom: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 30),
                    TextAppComponent(
                      value: 'Acolhimento e Escuta Psicológica',
                      fontWeight: FontWeight.w600,
                      fontFamily: AppFont.UnimedSlab,
                      color: AppColor.pantone7722C,
                      fontSize: 18,
                    ),
                    TextAppComponent(
                      value:
                          "Agendamento exclusivo com psicologia do trabalho. O atendimento é sigiloso e não passa pelo seu gestor.",
                      color: AppColor.neutral1,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      fontFamily: AppFont.UnimedSans,
                    ),
                    SizedBox(height: 10),
                    AnimatedSimpleCardsListMentalMed(
                      dataBenefits: controller.mentalMedService.benefitsMental,
                      onPressed: (BenefitMentalMedModel data) {
                        controller.mentalMedService.callWhatsapp(
                          data.title.toString(),
                        );
                      },
                    ),
                    SizedBox(height: 30),
                    TextAppComponent(
                      value: 'Práticas Integrativas de Saúde',
                      fontWeight: FontWeight.w600,
                      fontFamily: AppFont.UnimedSlab,
                      color: AppColor.pantone7722C,
                      fontSize: 18,
                    ),
                    TextAppComponent(
                      value:
                          "Esses serviços só podem ser solicitados com agendamento prévio do gestor, entre em contato com seu gestor para saber mais.",
                      color: AppColor.neutral1,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      fontFamily: AppFont.UnimedSans,
                    ),
                    SizedBox(height: 10),
                    AnimatedImgCardsListMentalMed(
                      dataBenefits: controller.mentalMedService.benefitsPhysic,
                      onPressed: (BenefitMentalMedModel data) {
                        controller.mentalMedService.showAlertManager(context);
                      },
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget labelSection({required String title, required String subtitle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontFamily: AppFont.UnimedSlab,
              color: AppColor.highlight9,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontFamily: AppFont.UnimedSans,
              color: AppColor.highlight10,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 22),
        ],
      ),
    );
  }

  Widget buildGallery() {
    return Column(
      children: [
        ValueListenableBuilder(
          valueListenable: controller.listGalleryPhotos,
          builder: (context, List<MediaModel> list, child) {
            if (list.isNotEmpty) {
              return Column(
                children: [
                  labelSection(
                    title: "Eventos Mentalmed",
                    subtitle: "Relembre nossos eventos.",
                  ),
                  SizedBox(
                    height: 265,
                    child: CarrouselImageAppComponent(
                      pageController: controller.pageSlideCtrl,
                      imageUrls: list.map((el) => el.bg).toList(),
                      titles: list.map((el) => el.title.toString()).toList(),
                      descriptions: list.map((el) => 'Ver detalhes').toList(),
                      onClick: (index) {
                        showDetailPostModal(context, list[index]);
                      },
                    ),
                  ),
                ],
              );
            } else {
              return Padding(
                padding: EdgeInsetsGeometry.all(10),
                child: Obx(
                  () => controller.isLoading.value == true
                      ? ProgressAppComponent()
                      : Container(),
                ),
              );
            }
          },
        ),
        const SizedBox(height: 22),
      ],
    );
  }

  void showDetailPostModal(BuildContext context, MediaModel data) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailPostModal(data: data)),
    );
  }

  void toScreenMenu(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MenuCollaboratorPage()),
    );
  }
}
