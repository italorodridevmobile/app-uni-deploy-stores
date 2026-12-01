import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../data/models/collaborator/profile.model.dart';
import '../../../../routers/app_routers.dart';
import '../../../../services/config.service.dart';
import '../../../../services/profile.service.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/card_profile_app.component.dart';
import '../../../utils/extensions/string_extensions.dart';
import '../../colleagues/view/colleague_navigation.dart';
import '../../update-profile/controller/update_profile.controller.dart';
import '../../update-profile/enums/status_ticket.enum.dart';
import '../../update-profile/view/update_address.dart';
import '../../update-profile/view/update_contact.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/profile.controller.dart';
import 'components/card_item_menu_profile.component.dart';

class ProfilePage extends GetView<ProfileController> {
  final ConfigService configService = Get.find<ConfigService>();
  final ProfileService profileService = Get.find<ProfileService>();
  final UpdateProfileController updateCtrl = Get.put(UpdateProfileController());

  ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    bool isProfileRouter = Get.currentRoute == RoutesApp.PERFIL;
    return Obx(() {
      return LoadingOverlay(
        color: Colors.white,
        isLoading: configService.isLoading,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            bottom: PreferredSize(
              preferredSize: Size(double.infinity, 0),
              child: ToolbarAppComponent(
                onPressedMenu: () {},
                title: "Perfil",
                showMenu: false,
                showBackButton: isProfileRouter ? true : false,
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: ValueListenableBuilder(
                valueListenable: profileService.dataProfile,
                builder: (context, data, child) {
                  if (data != null) {
                    return Column(
                      children: [
                        CardProfileAppComponent(showUpdateButton: true),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              if (!profileService.isAppleUser) ...[
                                CardItemMenuProfileComponent(
                                  label: 'Meu perfil público',
                                  description:
                                      'Bio, seguidores e sua posição no ranking',
                                  showBtnUpdate: false,
                                  onPressed: () =>
                                      ColleagueNavigation.openProfile(null),
                                ),
                                const SizedBox(height: 20),
                              ],
                              CardItemMenuProfileComponent(
                                label: 'Endereço',
                                description: getAddress(data),
                                showBtnUpdate: true,
                                onPressed: () async {
                                  if (profileService.isAppleUser) return;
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
                              const SizedBox(height: 20),
                              CardItemMenuProfileComponent(
                                label: 'Contato',
                                description: data.telefone != null
                                    ? StringExtensions.formatePhone(
                                        data.telefone.toString(),
                                      )
                                    : 'Não cadastrado',
                                showBtnUpdate: true,
                                onPressed: () async {
                                  if (profileService.isAppleUser) return;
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
                              const SizedBox(height: 20),
                              CardItemMenuProfileComponent(
                                label: 'Cartão de vacinas',
                                description: 'Visualize seu cartão',
                                showBtnUpdate: false,
                                onPressed: () {
                                  if (profileService.isAppleUser) return;
                                  Get.toNamed(RoutesApp.VACINAS);
                                },
                              ),
                              const SizedBox(height: 20),
                              CardItemMenuProfileComponent(
                                label: 'Exames',
                                description:
                                    'Visualize seu histórico de exames',
                                showBtnUpdate: false,
                                onPressed: () {
                                  if (profileService.isAppleUser) return;
                                  Get.toNamed(RoutesApp.EXAMES);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  } else {
                    return SizedBox(
                      height: 500,
                      child: Padding(
                        padding: EdgeInsetsGeometry.all(10),
                        child: ErrorScreen(
                          showButtonBack: false,
                          title: 'Não foi possível carregar seu perfil.',
                          tryAgainFunction: () {
                            profileService.loadDataProfile();
                          },
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
          ),
        ),
      );
    });
  }

  String getAddress(ProfileModel data) {
    final rua = StringExtensions.capitalizeFirst(data.rua ?? '');

    return '$rua, ${data.numero}, '
        '${StringExtensions.formateCEP(data.cep)} - '
        '${data.bairro ?? ''} ${data.cidade}, ${data.estado}';
  }

  void toScreenUpdateAddress(BuildContext context) {
    Navigator.push(
      Get.context!,
      MaterialPageRoute(
        builder: (context) => UpdateAddress(
          enableBackButton: true,
          showProgress: false,
          isUpdateAllProfile: false,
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
          isUpdateAllProfile: false,
        ),
      ),
    );
  }
}
