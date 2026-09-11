import 'dart:convert';
import 'dart:io';

import 'package:app_colabora_unimedjp/app/data/models/collaborator/collaborator.model.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/tab_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/text_app.component.dart';
import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/select_component_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/create_challenge.controller.dart';

class CreateChallengePage extends GetView<CreateChallengeController> {
  CreateChallengePage({super.key});

  final ConfigService configService = Get.find<ConfigService>();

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
              preferredSize: const Size(double.infinity, 0),
              child: ToolbarAppComponent(
                onPressedMenu: () {},
                onPressedBack: () {
                  Get.offAndToNamed(RoutesApp.DESAFIO_MENSAL);
                },
                title: "Criar nova meta",
                showMenu: false,
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: ValueListenableBuilder(
                    valueListenable: controller.availableMonths,
                    builder: (context, availableMonths, child) {
                      if (availableMonths.isNotEmpty) {
                        return buildForm();
                      } else if (configService.isLoading == false) {
                        return buildBlocked(context);
                      } else {
                        return Container();
                      }
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget buildForm() {
    return Column(
      children: [
        const SizedBox(height: 30),
        TextAppComponent(
          value: 'Crie uma meta para sua equipe',
          color: AppColor.pantone348C,
          fontSize: 24,
          fontFamily: AppFont.UnimedSlab,
          fontWeight: FontWeight.w300,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        TextAppComponent(
          fontWeight: FontWeight.w400,
          fontSize: 16,
          textAlign: TextAlign.center,
          fontFamily: AppFont.UnimedSans,
          color: AppColor.pantone7722C,
          value:
              'Cadastre uma meta para que seus liderados acumulem pontos ao alcançarem a meta.',
        ),
        const SizedBox(height: 20),
        ValueListenableBuilder(
          valueListenable: controller.availableMonths,
          builder: (context, availableMonths, child) {
            if (availableMonths.isNotEmpty) {
              List<MenuItemData> menuItemData = [
                MenuItemData(label: 'Selecione um mês', value: 0),
              ];

              List<MenuItemData> months = availableMonths
                  .map(
                    (month) => MenuItemData(
                      label: controller.getMonthName(month),
                      value: month,
                    ),
                  )
                  .toList();
              menuItemData.addAll(months);
              return Container(
                margin: EdgeInsets.only(left: 18, right: 18),
                width: double.infinity,
                child: SelectAppComponent(
                  primaryColor: AppColor.pantone348C,
                  menuItemData: menuItemData,
                  enabledBorder: true,
                  onChanged: (value) {
                    if (value != null) {
                      controller.onChangeMonth(value);
                    }
                  },
                ),
              );
            } else {
              return SizedBox(
                child: Center(
                  child: TextAppComponent(
                    value: 'Você já cadastrou desafios em todos os mêses.',
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: AppColor.pantone348C,
                  ),
                ),
              );
            }
          },
        ),
        const SizedBox(height: 20),
        TabsAppComponent(
          fontSize: 18,
          titlesTabs: ['Equipe', 'Participantes'],
          contentTabs: [
            ValueListenableBuilder(
              valueListenable: controller.collaborators,
              builder: (context, list, child) {
                return buildListUsers(
                  context: context,
                  list: list,
                  clearText: 'Todos os membros da equipe já foram selecioados.',
                  onPressed: (data) {
                    controller.onClickAddUser(data);
                  },
                );
              },
            ),
            ValueListenableBuilder(
              valueListenable: controller.usersSelected,
              builder: (context, list, child) {
                return buildListUsers(
                  context: context,
                  list: list,
                  clearText: 'Selecione membros da sua equipe.',
                  onPressed: (data) {
                    controller.onClickRemoveUser(data);
                  },
                );
              },
            ),
          ],
          onChangeIndex: (index) {},
        ),

        const SizedBox(height: 20),
        Row(
          children: [
            TextAppComponent(
              value: 'Evidência da meta',
              fontWeight: FontWeight.w700,
              fontFamily: AppFont.UnimedSans,
              color: AppColor.pantone7722C,
            ),
          ],
        ),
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
                    image: controller.previewPhotoFile.value != null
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
                  child: ValueListenableBuilder(
                    valueListenable: controller.isLoading,
                    builder: (context, isLoading, value) {
                      return isLoading == false
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 200,
                                    child: ButtonAppComponent(
                                      onPressed: controller.getPhotoFromCam,
                                      padding: EdgeInsetsGeometry.all(10),
                                      borderRadius: 100,
                                      label: 'Abrir câmera',
                                      color: AppColor.pantone7722C,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: 200,
                                    child: ButtonAppComponent(
                                      onPressed: controller.getPhotoFromGallery,
                                      padding: EdgeInsetsGeometry.all(10),
                                      borderRadius: 100,
                                      label: 'Selecionar da galeria',
                                      color: AppColor.pantone7722C,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ProgressAppComponent();
                    },
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        ValueListenableBuilder(
          valueListenable: controller.counterTextTitleEvent,
          builder: (context, int value, child) {
            return InputTextAppComponent(
              textEditingController: controller.editTitleCtrl,
              textInputAction: TextInputAction.next,
              labelText: "Titulo meta",
              hintText: "Informe o titulo",
              maxLength: 100,
              counterText: '${controller.counterTextTitleEvent.value}/100',
              onChanged: (value) {
                controller.counterTextTitleEvent.value = (100 - value.length);
              },
            );
          },
        ),
        const SizedBox(height: 20),
        ValueListenableBuilder(
          valueListenable: controller.counterTextObjectiveEvent,
          builder: (context, int value, child) {
            return InputTextAppComponent(
              textEditingController: controller.editObjectiveCtrl,
              textInputAction: TextInputAction.next,
              labelText: "Objetivo da meta",
              hintText: "Informe o objetivo",
              minLines: 3,
              maxLines: 3,
              maxLength: 200,
              counterText: '${controller.counterTextObjectiveEvent.value}/200',
              onChanged: (value) {
                controller.counterTextObjectiveEvent.value =
                    (200 - value.length);
              },
            );
          },
        ),
        const SizedBox(height: 20),
        ValueListenableBuilder(
          valueListenable: controller.counterTextRulesEvent,
          builder: (context, int value, child) {
            return InputTextAppComponent(
              textEditingController: controller.editRulesCtrl,
              textInputAction: TextInputAction.done,
              labelText: "Detalhes da meta",
              hintText: "Informe os detalhes",
              minLines: 5,
              maxLines: 5,
              maxLength: 200,
              counterText: '${controller.counterTextRulesEvent.value}/200',
              onChanged: (value) {
                controller.counterTextRulesEvent.value = (200 - value.length);
              },
            );
          },
        ),
        const SizedBox(height: 20),
        TextAppComponent(
          value:
              'Esteja ciente de que todas as metas criadas não podem ser excluídas por você, apenas pelo DHO para auditoria dos pontos.',
          color: AppColor.danger,
          fontWeight: FontWeight.w600,
        ),
        const SizedBox(height: 50),
        ValueListenableBuilder(
          valueListenable: controller.isLoading,
          builder: (context, isLoading, value) {
            return isLoading
                ? ProgressAppComponent()
                : Row(
                    children: [
                      Expanded(
                        child: ButtonAppComponent(
                          label: "Enviar meta",
                          color: AppColor.pantone382C,
                          textColor: AppColor.secondary,
                          padding: const EdgeInsets.all(0),
                          onPressed: () {
                            controller.sendChallenge(context);
                          },
                        ),
                      ),
                    ],
                  );
          },
        ),
        const SizedBox(height: 50),
      ],
    );
  }

  Widget buildListUsers({
    required BuildContext context,
    required List<CollaboratorModel> list,
    required Function(dynamic data) onPressed,
    required String clearText,
  }) {
    return list.isNotEmpty
        ? Container(
            height: 250,
            margin: EdgeInsets.only(left: 20, right: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColor.pantoneCFE2BC),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: list.length,
              itemBuilder: (context, index) {
                final data = list[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    onPressed(data);
                  },
                  child: Container(
                    margin: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: controller.isSelectedUser(data)
                          ? AppColor.pantone382C.withAlpha(60)
                          : AppColor.neutral4,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: EdgeInsetsGeometry.all(8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              'assets/images/avatar.png',
                              width: 30,
                              height: 30,
                              fit: BoxFit.cover,
                            ),
                          ),
                          TextAppComponent(
                            value: data.nomeUsuario.length > 25
                                ? '${data.nomeUsuario.substring(0, 25)}...'
                                : data.nomeUsuario,
                            color: AppColor.pantone7722C,
                            fontWeight: FontWeight.w600,
                          ),
                          controller.isSelectedUser(data)
                              ? Icon(Icons.close, color: AppColor.pantone7722C)
                              : Icon(Icons.add, color: AppColor.pantone7722C),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          )
        : Padding(
            padding: EdgeInsetsGeometry.all(16),
            child: TextAppComponent(value: clearText),
          );
  }

  Widget buildBlocked(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 50),
            Icon(Icons.block, size: 80, color: AppColor.pantone382C),
            const SizedBox(height: 30),
            TextAppComponent(
              value: 'Você não pode criar novas metas.',
              fontSize: 18,
              textAlign: TextAlign.center,
              fontWeight: FontWeight.w600,
              color: AppColor.pantone348C,
            ),
            const SizedBox(height: 16),
            TextAppComponent(
              value: 'Você só pode cadastrar doze metas ao ano.',
              fontSize: 16,
              textAlign: TextAlign.center,
              color: AppColor.pantone7722C,
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: ButtonAppComponent(
                    label: "Voltar ao menu",
                    color: AppColor.pantone382C,
                    textColor: AppColor.secondary,
                    padding: const EdgeInsets.all(0),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
