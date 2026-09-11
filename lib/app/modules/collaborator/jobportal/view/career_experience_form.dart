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

class CareerExperienceFormPage extends GetView<JobPortalController> {
  const CareerExperienceFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: controller.isEditingExperience
                ? 'Editar experiência'
                : 'Adicionar experiência',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: Obx(() => LoadingOverlay(
        progressIndicator: ProgressAppComponent(),
        isLoading: controller.isSavingExperience.value,
        child: SafeArea(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InputTextAppComponent(
                    labelText: 'Empresa',
                    textEditingController: controller.editExpEmpresaCtrl,
                    accentColor: AppColor.pantone348C,
                    showConfirmation: false,
                    showError: false,
                  ),
                  const SizedBox(height: 12),
                  InputTextAppComponent(
                    labelText: 'Cargo',
                    textEditingController: controller.editExpCargoCtrl,
                    accentColor: AppColor.pantone348C,
                    showConfirmation: false,
                    showError: false,
                  ),
                  const SizedBox(height: 12),
                  InputTextAppComponent(
                    labelText: 'Área',
                    textEditingController: controller.editExpAreaCtrl,
                    accentColor: AppColor.pantone348C,
                    showConfirmation: false,
                    showError: false,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ValueListenableBuilder(
                          valueListenable: controller.expDataInicial,
                          builder: (context, DateTime? date, __) {
                            return DateFieldComponent(
                              label: 'Data inicial',
                              date: date,
                              lastDate: DateTime.now(),
                              onPicked: (picked) =>
                                  controller.expDataInicial.value = picked,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ValueListenableBuilder(
                          valueListenable: controller.expTrabalhoAtualmente,
                          builder: (context, bool atual, __) {
                            return ValueListenableBuilder(
                              valueListenable: controller.expDataFinal,
                              builder: (context, DateTime? date, __) {
                                return DateFieldComponent(
                                  label: 'Data final',
                                  date: date,
                                  lastDate: DateTime.now(),
                                  enabled: !atual,
                                  onPicked: (picked) =>
                                      controller.expDataFinal.value = picked,
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder(
                    valueListenable: controller.expTrabalhoAtualmente,
                    builder: (context, bool atual, __) {
                      return Row(
                        children: [
                          CheckboxAppComponent(
                            initialValue: atual,
                            checkedBorderColor: AppColor.pantone348C,
                            checkedFillColor: AppColor.pantone348C.withAlpha(
                              30,
                            ),
                            iconColor: AppColor.pantone348C,
                            onChanged: (val) {
                              controller.expTrabalhoAtualmente.value = val;
                              if (val) controller.expDataFinal.value = null;
                            },
                          ),
                          const SizedBox(width: 10),
                          TextAppComponent(
                            value: 'Trabalho atualmente aqui',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColor.pantone7722C,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  InputTextAppComponent(
                    labelText: 'Principais atividades',
                    textEditingController: controller.editExpAtividadesCtrl,
                    minLines: 3,
                    maxLines: 5,
                    accentColor: AppColor.pantone348C,
                    showConfirmation: false,
                    showError: false,
                  ),
                  const SizedBox(height: 12),
                  InputTextAppComponent(
                    labelText: 'Principais resultados (opcional)',
                    textEditingController: controller.editExpResultadosCtrl,
                    minLines: 2,
                    maxLines: 4,
                    accentColor: AppColor.pantone348C,
                    showConfirmation: false,
                    showError: false,
                  ),
                  const SizedBox(height: 16),
                  ValueListenableBuilder(
                    valueListenable: controller.errorExperienceForm,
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
                        label: 'Salvar experiência',
                        padding: const EdgeInsets.all(0),
                        onPressed: controller.isSavingExperience.value
                            ? null
                            : () async {
                                final ok = controller.isEditingExperience
                                    ? await controller.updateExperience()
                                    : await controller.addExperience();
                                if (ok) Get.back();
                              },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      )),
    );
  }
}
