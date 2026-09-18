import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/select_component_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';
import '../enums/education_status.enum.dart';
import 'components/date_field.component.dart';

class CareerEducationFormPage extends GetView<JobPortalController> {
  const CareerEducationFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: controller.isEditingEducation
                ? 'Editar formação'
                : 'Adicionar formação',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: Obx(() => LoadingOverlay(
        progressIndicator: ProgressAppComponent(),
        isLoading: controller.isSavingEducation.value,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InputTextAppComponent(
                  labelText: 'Instituição',
                  textEditingController: controller.editEduInstituicaoCtrl,
                  accentColor: AppColor.pantone348C,
                  showConfirmation: false,
                  showError: false,
                ),
                const SizedBox(height: 12),
                InputTextAppComponent(
                  labelText: 'Curso',
                  textEditingController: controller.editEduCursoCtrl,
                  accentColor: AppColor.pantone348C,
                  showConfirmation: false,
                  showError: false,
                ),
                const SizedBox(height: 12),
                InputTextAppComponent(
                  labelText: 'Grau de formação',
                  hintText: 'Ex.: Graduação, Pós-graduação, Técnico',
                  textEditingController: controller.editEduGrauCtrl,
                  accentColor: AppColor.pantone348C,
                  showConfirmation: false,
                  showError: false,
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder(
                  valueListenable: controller.eduSituacao,
                  builder: (context, EducationStatusEnum situacao, __) {
                    return SelectAppComponent(
                      primaryColor: AppColor.pantone348C,
                      labelText: 'Situação',
                      initialValue: situacao,
                      menuItemData: EducationStatusEnum.values
                          .map((e) => MenuItemData(label: e.label, value: e))
                          .toList(),
                      onChanged: (val) => controller.eduSituacao.value = val,
                    );
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ValueListenableBuilder(
                        valueListenable: controller.eduDataInicial,
                        builder: (context, DateTime? date, __) {
                          return DateFieldComponent(
                            label: 'Data inicial',
                            date: date,
                            onPicked: (picked) =>
                                controller.eduDataInicial.value = picked,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ValueListenableBuilder(
                        valueListenable: controller.eduDataFinal,
                        builder: (context, DateTime? date, __) {
                          return DateFieldComponent(
                            label: 'Data final',
                            date: date,
                            onPicked: (picked) =>
                                controller.eduDataFinal.value = picked,
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ValueListenableBuilder(
                  valueListenable: controller.errorEducationForm,
                  builder: (context, error, __) {
                    if (error == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextAppComponent(
                        value: error,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColor.danger,
                      ),
                    );
                  },
                ),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: Obx(
                    () => ButtonAppComponent(
                      label: 'Salvar formação',
                      padding: const EdgeInsets.all(0),
                      onPressed: controller.isSavingEducation.value
                          ? null
                          : () async {
                              final ok = controller.isEditingEducation
                                  ? await controller.updateEducation()
                                  : await controller.addEducation();
                              if (ok) Get.back();
                            },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      )),
    );
  }
}
