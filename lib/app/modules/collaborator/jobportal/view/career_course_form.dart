import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/checkbox_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';
import 'components/date_field.component.dart';

class CareerCourseFormPage extends GetView<JobPortalController> {
  const CareerCourseFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: controller.isEditingCourse
                ? 'Editar curso'
                : 'Adicionar curso',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: Obx(() => LoadingOverlay(
        progressIndicator: ProgressAppComponent(),
        isLoading: controller.isSavingCourse.value,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InputTextAppComponent(
                  labelText: 'Nome do curso',
                  textEditingController: controller.editCourseNomeCtrl,
                  accentColor: AppColor.pantone348C,
                  showConfirmation: false,
                  showError: false,
                ),
                const SizedBox(height: 12),
                InputTextAppComponent(
                  labelText: 'Instituição',
                  textEditingController: controller.editCourseInstituicaoCtrl,
                  accentColor: AppColor.pantone348C,
                  showConfirmation: false,
                  showError: false,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ValueListenableBuilder(
                        valueListenable: controller.courseData,
                        builder: (context, DateTime? date, __) {
                          return DateFieldComponent(
                            label: 'Data',
                            date: date,
                            lastDate: DateTime.now(),
                            onPicked: (picked) =>
                                controller.courseData.value = picked,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InputTextAppComponent(
                        labelText: 'Carga horária (h)',
                        textEditingController:
                            controller.editCourseCargaHorariaCtrl,
                        textInputType: TextInputType.number,
                        accentColor: AppColor.pantone348C,
                        showConfirmation: false,
                        showError: false,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                InputTextAppComponent(
                  labelText: 'Link (opcional)',
                  hintText: 'https://...',
                  textEditingController: controller.editCourseLinkCtrl,
                  accentColor: AppColor.pantone348C,
                  showConfirmation: false,
                  showError: false,
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder(
                  valueListenable: controller.coursePossuiCertificado,
                  builder: (context, bool possui, __) {
                    return Row(
                      children: [
                        CheckboxAppComponent(
                          initialValue: possui,
                          checkedBorderColor: AppColor.pantone348C,
                          checkedFillColor: AppColor.pantone348C.withAlpha(30),
                          iconColor: AppColor.pantone348C,
                          onChanged: (val) =>
                              controller.coursePossuiCertificado.value = val,
                        ),
                        const SizedBox(width: 10),
                        TextAppComponent(
                          value: 'Este curso emitiu certificação',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColor.pantone7722C,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                ValueListenableBuilder(
                  valueListenable: controller.errorCourseForm,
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
                      label: 'Salvar curso',
                      padding: const EdgeInsets.all(0),
                      onPressed: controller.isSavingCourse.value
                          ? null
                          : () async {
                              final ok = controller.isEditingCourse
                                  ? await controller.updateCourse()
                                  : await controller.addCourse();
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
