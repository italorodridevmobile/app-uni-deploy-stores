import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../config/colors/colors.dart';
import '../../../../services/config.service.dart';
import '../../../../services/face_scanner.service.dart';
import '../../../../services/profile.service.dart';
import '../../../utils/components/alerts/popup_double_app.component.dart';
import '../../../utils/components/avatar_app.component.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/update_profile.controller.dart';
import '../enums/status_ticket.enum.dart';
import 'components/face_scanner.dart';
import 'components/progress.component.dart';

class UpdatePhoto extends StatefulWidget {
  UpdateProfileController ctrl;
  final bool enableBackButton;
  final bool showProgress;
  final bool isUpdateAllProfile;

  UpdatePhoto({
    super.key,
    required this.ctrl,
    required this.enableBackButton,
    required this.showProgress,
    required this.isUpdateAllProfile,
  });

  @override
  State<UpdatePhoto> createState() => _UpdatePhotoState();
}

class _UpdatePhotoState extends State<UpdatePhoto> {
  final UpdateProfileController ctrl = Get.put(UpdateProfileController());
  final ConfigService configService = Get.find<ConfigService>();
  final ProfileService profileService = Get.find<ProfileService>();

  final FaceScannerService faceScannerService = Get.find<FaceScannerService>();

  String? get photoBase64 => profileService.dataProfile.value?.photo;
  
  @override
  void dispose() {
    ctrl.resetData();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 30),
                _buildAvatar(),
                const SizedBox(height: 20),
                _buildCaptureButton(),
                const SizedBox(height: 50),
                TextAppComponent(
                  value:
                      'Leia as instruções para capturar \nsua foto corretamente.',
                  textAlign: TextAlign.center,
                  fontSize: 14,
                  color: AppColor.neutral1,
                ),
                SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    showAlertExamplePhoto(context);
                  },
                  child: TextAppComponent(
                    value: 'Ver instruções',
                    color: AppColor.pantone348C,
                  ),
                ),
                const SizedBox(height: 8),
                TextAppComponent(
                  value:
                      'A detecção do rosto é feita apenas no seu aparelho, para ajudar no enquadramento. A foto enviada será usada no seu cadastro funcional.',
                  textAlign: TextAlign.center,
                  fontSize: 12,
                  color: AppColor.neutral1,
                ),
                const SizedBox(height: 50),
                _buildSubmitSection(),
                Obx(() {
                  return ctrl.isLoading.value == false
                      ? Container()
                      : Padding(
                          padding: EdgeInsets.only(top: 50),
                          child: ProgressAppComponent(),
                        );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(0),
        child: ToolbarAppComponent(
          title: "Foto",
          showMenu: false,
          onPressedMenu: () {},
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        if (widget.showProgress)
          ProgressBarUpdateProfile(
            actualProgress: 2,
            totalProgress: 3,
            color: AppColor.success,
          ),
        const SizedBox(height: 10),
        RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(fontSize: 22, color: AppColor.pantone348C),
            children: [
              TextSpan(
                text: "Aqui você pode atualizar sua",
                style: TextStyle(height: 0.96),
              ),
              TextSpan(
                text: " foto profissional.",
                style: TextStyle(height: 0.96, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar() {
    return Center(
      child: ValueListenableBuilder<File?>(
        valueListenable: ctrl.previewPhotoFile,
        builder: (_, file, __) {
          if (file == null) {
            return AvatarAppComponent(
              borderColor: AppColor.pantone348C,
              radius: 100,
              base64: photoBase64,
              imageUrl: 'assets/images/avatar.jpg',
            );
          }

          return AvatarAppComponent(
            imageUrl: file.path,
            imageFile: file,
            radius: 100,
            borderColor: AppColor.pantone7722C,
          );
        },
      ),
    );
  }

  Widget _buildCaptureButton() {
    return ValueListenableBuilder<File?>(
      valueListenable: ctrl.previewPhotoFile,
      builder: (_, file, __) {
        return Obx(() {
          if (configService.isLoading) return const SizedBox();

          return SizedBox(
            width: 250,
            child: ButtonAppComponent(
              label: file != null
                  ? 'Capturar foto novamente'
                  : 'Iniciar captura da foto',
              color: AppColor.pantone348C,
              textColor: Colors.white,
              borderRadius: 100,
              padding: const EdgeInsets.all(10),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FaceScannerView(ctrl: ctrl),
                  ),
                );
              },
            ),
          );
        });
      },
    );
  }

  Widget _buildSubmitSection() {
    return ValueListenableBuilder<File?>(
      valueListenable: ctrl.previewPhotoFile,
      builder: (_, file, __) {
        return Obx(() {
          return ctrl.isLoading.value == false
              ? file != null
                    ? Column(
                        children: [
                          ButtonAppComponent(
                            label: 'Solicitar atualização',
                            color: AppColor.pantone348C,
                            textColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 25,
                              vertical: 5,
                            ),
                            onPressed: () {
                              ctrl.saveData(
                                context: context,
                                typeUpdate: TypeTicketEnum.FOTO,
                              );
                            },
                          ),
                        ],
                      )
                    : Container()
              : Container();
        });
      },
    );
  }

  showAlertExamplePhoto(BuildContext context) async {
    await PopupDoubleAppComponent.show(
      context,
      imageUrl: 'assets/images/photo_example.jpg',
      titleText: 'Foto de Exemplo',
      contentText: 'A foto deve ter aparência profissional: rosto centralizado, de frente, diante de uma parede clara e em ambiente bem iluminado. Não use boné ou óculos escuros (acessórios de uso religioso são permitidos). Não são aceitas fotos sem camisa, deitado ou com outras pessoas.',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.neutral1,
      fontSizeTitle: 18,
      titleButton1: 'Voltar',
      textColorBtn1: AppColor.pantone348C,
      borderColorBtn1: AppColor.pantone348C,
      backgroundColorBtn1: Colors.transparent,
      onPressedBtn1: () {},
      titleButton2: 'Entendi',
      textColorBtn2: Colors.white,
      backgroundColorBtn2: AppColor.pantone348C,
      borderColorBtn2: AppColor.pantone348C,
      onPressedBtn2: () {},
    );
  }
}
