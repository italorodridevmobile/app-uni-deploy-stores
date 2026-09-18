import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';

class CareerProfilePersonalFormPage extends GetView<JobPortalController> {
  const CareerProfilePersonalFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    final fromApplication = controller.jobPendingApplication.value != null;

    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Dados pessoais',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: Obx(
        () => LoadingOverlay(
          progressIndicator: ProgressAppComponent(),
          isLoading: controller.isSavingProfile.value,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (fromApplication) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColor.pantone382C.withAlpha(30),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextAppComponent(
                        value:
                            'Para se candidatar, primeiro precisamos que você crie seu perfil profissional. Isso será usado em todas as suas próximas candidaturas.',
                        fontSize: 13,
                        color: AppColor.pantone7722C,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextAppComponent(
                    value: 'Dados pessoais e profissionais',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppFont.UnimedSlab,
                    color: AppColor.pantone7722C,
                  ),
                  const SizedBox(height: 12),
                  InputTextAppComponent(
                    labelText: 'Nome completo',
                    textEditingController: controller.editNomeCtrl,
                    accentColor: AppColor.pantone348C,
                    enabled: false,
                    showConfirmation: false,
                    showError: false,
                  ),
                  const SizedBox(height: 12),
                  InputTextAppComponent(
                    labelText: 'E-mail',
                    textEditingController: controller.editEmailCtrl,
                    textInputType: TextInputType.emailAddress,
                    accentColor: AppColor.pantone348C,
                    enabled: false,
                    showConfirmation: false,
                    showError: false,
                  ),
                  const SizedBox(height: 12),
                  InputTextAppComponent(
                    labelText: 'Telefone',
                    textEditingController: controller.editTelefoneCtrl,
                    textInputType: TextInputType.phone,
                    maxLength: 15,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      TelefoneInputFormatter(),
                    ],
                    accentColor: AppColor.pantone348C,
                    showConfirmation: false,
                    showError: false,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InputTextAppComponent(
                          labelText: 'Cidade',
                          textEditingController: controller.editCidadeCtrl,
                          accentColor: AppColor.pantone348C,
                          showConfirmation: false,
                          showError: false,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InputTextAppComponent(
                          labelText: 'Estado',
                          textEditingController: controller.editEstadoCtrl,
                          accentColor: AppColor.pantone348C,
                          showConfirmation: false,
                          showError: false,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  InputTextAppComponent(
                    labelText: 'LinkedIn',
                    hintText: 'https://linkedin.com/in/seu-usuario',
                    textEditingController: controller.editLinkedinCtrl,
                    accentColor: AppColor.pantone348C,
                    showConfirmation: false,
                    showError: false,
                  ),
                  const SizedBox(height: 12),
                  InputTextAppComponent(
                    labelText: 'Portfólio',
                    hintText: 'https://...',
                    textEditingController: controller.editPortfolioCtrl,
                    accentColor: AppColor.pantone348C,
                    showConfirmation: false,
                    showError: false,
                  ),
                  const SizedBox(height: 12),
                  InputTextAppComponent(
                    labelText: 'GitHub',
                    hintText: 'https://github.com/seu-usuario',
                    textEditingController: controller.editGithubCtrl,
                    accentColor: AppColor.pantone348C,
                    showConfirmation: false,
                    showError: false,
                  ),
                  const SizedBox(height: 12),
                  InputTextAppComponent(
                    labelText: 'Outros links profissionais',
                    hintText: 'https://...',
                    textEditingController: controller.editOutrosLinksCtrl,
                    accentColor: AppColor.pantone348C,
                    showConfirmation: false,
                    showError: false,
                  ),
                  const SizedBox(height: 24),
                  TextAppComponent(
                    value: 'Resumo profissional',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppFont.UnimedSlab,
                    color: AppColor.pantone7722C,
                  ),
                  const SizedBox(height: 4),
                  TextAppComponent(
                    value:
                        'Fale brevemente sobre sua experiência, objetivos e áreas de conhecimento.',
                    fontSize: 12,
                    color: AppColor.neutral1,
                  ),
                  const SizedBox(height: 12),
                  InputTextAppComponent(
                    labelText: 'Sobre mim profissionalmente',
                    textEditingController: controller.editResumoCtrl,
                    minLines: 4,
                    maxLines: 6,
                    maxLength: JobPortalController.resumoMaxLength,
                    accentColor: AppColor.pantone348C,
                    showConfirmation: false,
                    showError: false,
                  ),
                  ValueListenableBuilder(
                    valueListenable: controller.editResumoCtrl,
                    builder: (context, value, __) {
                      return Align(
                        alignment: Alignment.centerRight,
                        child: TextAppComponent(
                          value:
                              '${value.text.length}/${JobPortalController.resumoMaxLength}',
                          fontSize: 11,
                          color: AppColor.neutral1,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder(
                    valueListenable: controller.errorPersonalDataForm,
                    builder: (context, error, __) {
                      if (error == null) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TextAppComponent(
                          value: error,
                          fontSize: 12,
                          color: AppColor.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: Obx(
                      () => ButtonAppComponent(
                        label: fromApplication
                            ? 'Salvar e continuar'
                            : 'Salvar perfil',
                        padding: const EdgeInsets.all(0),
                        onPressed: controller.isSavingProfile.value
                            ? null
                            : () async {
                                final success = await controller
                                    .saveCareerProfile();
                                if (!success) return;

                                if (fromApplication) {
                                  Get.toNamed(
                                    RoutesApp.JOBPORTAL_APPLICATION_REVIEW,
                                  );
                                } else {
                                  if (Get.context != null) {
                                    await SnackbarAppComponent.show(
                                      Get.context!,
                                      text:
                                          'Perfil profissional atualizado com sucesso.',
                                    );
                                  }
                                  Get.back();
                                }
                              },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
