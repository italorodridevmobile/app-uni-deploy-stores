import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/update-profile/controller/update_profile.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/update-profile/enums/status_ticket.enum.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/update-profile/view/update_photo.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/avatar_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/text_app.component.dart';
import 'package:app_colabora_unimedjp/app/services/profile.service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';

class CardProfileAppComponent extends StatelessWidget {
  final ProfileService profileService = Get.find<ProfileService>();
  final UpdateProfileController updateCtrl = Get.put(UpdateProfileController());

  final bool showUpdateButton;

  CardProfileAppComponent({this.showUpdateButton = false});

  void toScreenUpdatePhoto(BuildContext context) {
    Navigator.push(
      Get.context!,
      MaterialPageRoute(
        builder: (context) => UpdatePhoto(
          ctrl: updateCtrl,
          enableBackButton: true,
          showProgress: false,
          isUpdateAllProfile: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? photoBase64;

    if (profileService.dataProfile.value != null) {
      photoBase64 = profileService.dataProfile.value!.photo;
    }

    return ValueListenableBuilder(
      valueListenable: profileService.dataProfile,
      builder: (context, data, child) {
        if (data != null) {
          return Padding(
            padding: const EdgeInsets.only(top: 20, right: 20, left: 30),
            child: Row(
              children: [
                AvatarAppComponent(
                  borderColor: AppColor.primary,
                  base64: photoBase64,
                  imageUrl: 'assets/images/avatar.jpg',
                ),
                const SizedBox(width: 8),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextAppComponent(
                      value: data.nomeUsuario.toString(),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      fontFamily: AppFont.UnimedSlab,
                      color: AppColor.primary,
                    ),
                    TextAppComponent(
                      value: 'Matricula: ${data.matricula ?? 'Indisponível'}',
                      fontSize: 13,
                      color: AppColor.pantone7722C,
                    ),
                    if (showUpdateButton)
                      InkWell(
                        onTap: () async {
                          if (profileService.isAppleUser) return;
                          updateCtrl.setIsUpdateAllProfile(true);
                          bool hasRecentTicket = await updateCtrl
                              .checkAndHandleRecentTicket(TypeTicketEnum.FOTO);
                          if (!hasRecentTicket) {
                            updateCtrl.resetData();
                            toScreenUpdatePhoto(context);
                          }
                        },
                        child: TextComponent(
                          value: 'Atualizar foto',
                          decoration: TextDecoration.underline,
                          decorationColor: AppColor.highlight4,
                          fontWeight: FontWeight.w400,
                          fontSize: 13,
                          color: AppColor.highlight4,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        } else {
          return Container();
        }
      },
    );
  }
}
