import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/collaborator/profile.model.dart';
import '../../../../data/urls/urls.dart';
import '../../../../routers/app_routers.dart';
import '../../../../services/config.service.dart';
import '../../../../services/profile.service.dart';
import '../../../utils/components/avatar_app.component.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/checkbox_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../../../utils/extensions/string_extensions.dart';
import '../controller/update_profile.controller.dart';
import '../enums/status_ticket.enum.dart';
import 'update_address.dart';
import 'update_contact.dart';
import 'update_photo.dart';

class UpdateProfilePage extends GetView<UpdateProfileController> {
  bool isInitApp;
  UpdateProfilePage({super.key, required this.isInitApp});

  final UpdateProfileController updateCtrl = Get.put(UpdateProfileController());
  final ConfigService configService = Get.find<ConfigService>();
  final ProfileService profileService = Get.find<ProfileService>();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Obx(() {
        return LoadingOverlay(
          isLoading: configService.isLoading,
          progressIndicator: ProgressAppComponent(),
          child: Scaffold(
            appBar: AppBar(
              bottom: PreferredSize(
                preferredSize: Size(double.infinity, 0),
                child: ToolbarAppComponent(
                  onPressedMenu: () {},
                  title: "Atualização cadastral",
                  showMenu: false,
                  onPressedBack: () {
                    if (isInitApp) {
                      Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
                    } else {
                      Get.back();
                    }
                  },
                ),
              ),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsetsGeometry.all(10),
                  child: Column(
                    children: [
                      SizedBox(height: 30),
                      TextAppComponent(
                        value: 'Atualização Cadastral',
                        color: AppColor.pantone348C,
                        fontSize: 24,
                        fontFamily: AppFont.UnimedSlab,
                        fontWeight: FontWeight.w600,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      Padding(
                        padding: EdgeInsetsGeometry.all(16),
                        child: TextAppComponent(
                          fontWeight: FontWeight.w400,
                          fontSize: 16,
                          textAlign: TextAlign.center,
                          fontFamily: AppFont.UnimedSans,
                          color: AppColor.pantone7722C,
                          value:
                              'Atualize seus dados direto pelo app para manter seu cadastro atualizado sem necessidade de ir até o RH presencial.',
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextAppComponent(
                          fontSize: 12,
                          textAlign: TextAlign.center,
                          fontFamily: AppFont.UnimedSans,
                          color: AppColor.neutral1,
                          value:
                              'Seus dados e documentos serão usados exclusivamente pelo RH para atualizar seu cadastro funcional, conforme nossa Política de Privacidade.',
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            launchUrl(Uri.parse(TERMOS_USO_PRIVACIDADE)),
                        child: TextAppComponent(
                          value: 'Ver Termos de Uso e Privacidade',
                          fontSize: 12,
                          color: AppColor.primary,
                        ),
                      ),
                      SizedBox(height: 20),
                      ValueListenableBuilder(
                        valueListenable: profileService.dataProfile,
                        builder: (context, data, child) {
                          if (data != null) {
                            return Column(
                              children: [
                                buildCardPhoto(
                                  isChecked: false,
                                  title: 'Foto atual',
                                  photo: data.photo ?? '',
                                  onPressed: () async {
                                    updateCtrl.setIsUpdateAllProfile(true);
                                    bool hasRecentTicket = await updateCtrl
                                        .checkAndHandleRecentTicket(
                                          TypeTicketEnum.FOTO,
                                        );
                                    if (!hasRecentTicket) {
                                      updateCtrl.resetData();
                                      toScreenUpdatePhoto(context);
                                    }
                                  },
                                ),
                                buildCard(
                                  isChecked: false,
                                  title: 'Endereço atual',
                                  description: getAddress(data),
                                  onPressed: () async {
                                    updateCtrl.setIsUpdateAllProfile(true);
                                    bool hasRecentTicket = await updateCtrl
                                        .checkAndHandleRecentTicket(
                                          TypeTicketEnum.ENDERECO,
                                        );
                                    if (!hasRecentTicket) {
                                      updateCtrl.resetData();
                                      toScreenUpdateAddress(context);
                                    }
                                  },
                                ),
                                buildCard(
                                  isChecked: false,
                                  title: 'Telefone atual',
                                  description: data.telefone != null
                                      ? StringExtensions.formatePhone(
                                          data.telefone.toString(),
                                        )
                                      : 'Não cadastrado',
                                  onPressed: () async {
                                    updateCtrl.setIsUpdateAllProfile(true);
                                    bool hasRecentTicket = await updateCtrl
                                        .checkAndHandleRecentTicket(
                                          TypeTicketEnum.TELEFONE,
                                        );
                                    if (!hasRecentTicket) {
                                      updateCtrl.resetData();
                                      toScreenUpdateContact(context);
                                    }
                                  },
                                ),
                                SizedBox(height: 30),
                                buildButtonNext(context),
                              ],
                            );
                          }

                          return buildButtonNext(context);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTerms() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Row(
        children: [
          CheckboxAppComponent(
            initialValue: false,
            iconColor: Colors.white,
            checkedBorderColor: AppColor.pantone348C,
            checkedFillColor: AppColor.pantone348C,
            onChanged: (value) {
              FocusManager.instance.primaryFocus?.unfocus();
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextAppComponent(
              value:
                  'Declaro, sob minha responsabilidade, que todas as informações prestadas são verdadeiras.',
            ),
          ),
        ],
      ),
    );
  }

  Widget buildButtonNext(BuildContext context) {
    return Padding(
      padding: EdgeInsetsGeometry.only(left: 30, right: 30, top: 30),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ButtonAppComponent(
                  label: 'Meus dados já estão atualizados',
                  padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                  borderRadius: 12,
                  onPressed: () {
                    controller.saveUpdateProgress();
                    Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 30),
          Row(
            children: [
              Expanded(
                child: ButtonAppComponent(
                  label: 'Ir para menu',
                  padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                  borderRadius: 12,
                  onPressed: () {
                    Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildCard({
    required bool isChecked,
    required String title,
    required String description,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColor.pantone348C.withAlpha(30),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: Padding(
          padding: EdgeInsets.all(8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextComponent(
                      value: title,
                      fontWeight: FontWeight.w800,
                      color: AppColor.pantone7722C,
                      fontFamily: AppFont.UnimedSans,
                      fontSize: 16,
                    ),
                    SizedBox(height: 8),
                    TextAppComponent(
                      value: description,
                      color: AppColor.neutral1,
                      fontFamily: AppFont.UnimedSans,
                      fontSize: 16,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              SizedBox(width: 8),

              TextButton(
                onPressed: onPressed,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextComponent(
                      value: 'Atualizar',
                      fontWeight: FontWeight.w800,
                      color: AppColor.pantone348C,
                      fontFamily: AppFont.UnimedSans,
                      fontSize: 16,
                    ),
                    Icon(
                      Icons.edit_outlined,
                      color: AppColor.pantone348C,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCardPhoto({
    required bool isChecked,
    required String title,
    required String photo,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColor.pantone348C.withAlpha(30),
          borderRadius: BorderRadius.all(Radius.circular(25)),
        ),
        child: Padding(
          padding: EdgeInsetsGeometry.all(8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextComponent(
                    value: title,
                    fontWeight: FontWeight.w800,
                    color: AppColor.pantone7722C,
                    fontFamily: AppFont.UnimedSans,
                    fontSize: 16,
                  ),
                  AvatarAppComponent(base64: photo),
                ],
              ),
              TextButton(
                onPressed: () {
                  onPressed();
                },
                child: Row(
                  children: [
                    TextComponent(
                      value: 'Atualizar',
                      fontWeight: FontWeight.w800,
                      color: AppColor.pantone348C,
                      fontFamily: AppFont.UnimedSans,
                      fontSize: 16,
                    ),
                    Icon(
                      Icons.edit_outlined,
                      color: AppColor.pantone348C,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String getAddress(ProfileModel data) {
    final rua = StringExtensions.capitalizeFirst(data.rua ?? '');

    return '$rua, ${data.numero}, \n ${StringExtensions.formateCEP(data.cep)} - ${data.bairro ?? ''} ${data.cidade}, ${data.estado}';
  }

  void toScreenUpdatePhoto(BuildContext context) {
    Navigator.push(
      Get.context!,
      MaterialPageRoute(
        builder: (context) => UpdatePhoto(
          ctrl: updateCtrl,
          enableBackButton: true,
          showProgress: false,
          isUpdateAllProfile: true,
        ),
      ),
    );
  }

  void toScreenUpdateAddress(BuildContext context) {
    Navigator.push(
      Get.context!,
      MaterialPageRoute(
        builder: (context) => UpdateAddress(
          enableBackButton: true,
          showProgress: false,
          isUpdateAllProfile: true,
        ),
      ),
    );
  }

  void toScreenUpdateContact(BuildContext context) {
    Navigator.push(
      Get.context!,
      MaterialPageRoute(
        builder: (context) => UpdateContact(
          enableBackButton: true,
          showProgress: false,
          isUpdateAllProfile: true,
        ),
      ),
    );
  }
}
