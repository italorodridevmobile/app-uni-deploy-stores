
import 'dart:io';

import 'package:app_colabora_unimedjp/app/modules/utils/components/text_app.component.dart';
import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/conquest.controller.dart';

class RegisterConquestPage extends GetView<ConquestController> {
  ConfigService configService = Get.find<ConfigService>();

  RegisterConquestPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return LoadingOverlay(
        color: Colors.black.withAlpha(40),
        isLoading: configService.isLoading,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          appBar: AppBar(
            bottom: PreferredSize(
              preferredSize: Size(double.infinity, 0),
              child: ToolbarAppComponent(
                onPressedMenu: () {},
                title: "Nova Conquista",
                showMenu: false,
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: Column(
                    children: [
                      SizedBox(height: 30),
                      TextAppComponent(
                        value: 'Compartilhe sua \nconquista com a gente',
                        color: AppColor.pantone348C,
                        fontSize: 24,
                        fontFamily: AppFont.UnimedSlab,
                        fontWeight: FontWeight.w300,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      TextAppComponent(
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                        textAlign: TextAlign.center,
                        fontFamily: AppFont.UnimedSans,
                        color: AppColor.pantone7722C,
                        value:
                            'Tem uma nova conquista ou certificado? Envie aqui! Suas conquistas nos ajudam a identificar novas oportunidades para você.',
                      ),
                      SizedBox(height: 8),
                      ValueListenableBuilder(
                        valueListenable: controller.previewPhotoFile,
                        builder: (context, File? file, child) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                height: 250,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(16),
                                  image:
                                      controller.previewPhotoFile.value != null
                                      ? DecorationImage(
                                          image: FileImage(
                                            controller.previewPhotoFile.value!,
                                          ),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: controller.previewPhotoFile.value == null
                                    ? Center(
                                        child: Icon(
                                          Icons.image,
                                          size: 60,
                                          color: Colors.grey,
                                        ),
                                      )
                                    : null,
                              ),

                              Container(
                                height: 250,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: AppColor.neutral2.withAlpha(60),
                                ),
                              ),

                              Obx(() {
                                final isLoading = controller.isLoading.value;
                                return isLoading == false
                                    ? Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const SizedBox(height: 10),
                                          SizedBox(
                                            width: 200,
                                            child: ButtonAppComponent(
                                              onPressed: controller
                                                  .getPhotoFromGallery,
                                              padding: EdgeInsetsGeometry.all(
                                                10,
                                              ),
                                              borderRadius: 100,
                                              label: 'Selecionar da galeria',
                                              color: AppColor.pantone7722C,
                                            ),
                                          ),
                                        ],
                                      )
                                    : ProgressAppComponent();
                              }),
                            ],
                          );
                        },
                      ),

                      SizedBox(height: 8),
                      InputTextAppComponent(
                        textEditingController: controller.editTitleCtrl,
                        textInputAction: TextInputAction.next,
                        labelText: "Nome do certificado",
                        hintText: "Informe o nome",
                      ),
                      SizedBox(height: 20),
                      InputTextAppComponent(
                        textEditingController: controller.editDescriptionCtrl,
                        textInputAction: TextInputAction.next,
                        labelText: "Aprendizado",
                        hintText: "O que você aprendeu?",
                        minLines: 5,
                        maxLines: 5,
                      ),
                      SizedBox(height: 20),
                      TextAppComponent(
                        color: AppColor.danger,
                        fontWeight: FontWeight.w600,
                        value:
                            'Obs: A foto do certificado precisa ter uma boa qualidade, adicione o titulo do seu certificado e a descrição sobre seu aprendizado.',
                      ),
                      SizedBox(height: 50),
                      Row(
                        children: [
                          Expanded(
                            child: Obx(
                              () => SizedBox(
                                height: 42,
                                child: controller.isLoading.value == true
                                    ? ProgressAppComponent()
                                    : ButtonAppComponent(
                                        label: "Cadastrar",
                                        color: AppColor.pantone382C,
                                        textColor: AppColor.secondary,
                                        padding: const EdgeInsets.all(0),
                                        onPressed: () {
                                          controller.sendConquest();
                                        },
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 50),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
