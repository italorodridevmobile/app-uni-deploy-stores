import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/jobportal/internal_job.model.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/locked_feature_overlay.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';

class ApplicationReviewPage extends GetView<JobPortalController> {
  const ApplicationReviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Revisar candidatura',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: controller.careerProfile,
        builder: (context, _, __) => LockedFeatureOverlayComponent(
          isLocked: !controller.isCareerProfileComplete,
          child: Obx(
            () => LoadingOverlay(
              progressIndicator: ProgressAppComponent(),
              isLoading: controller.isConfirmingApplication.value,
              child: SafeArea(
                child: ValueListenableBuilder(
                  valueListenable: controller.jobPendingApplication,
                  builder: (context, InternalJobModel? job, __) {
                    if (job == null) return const SizedBox.shrink();

                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextAppComponent(
                                  value: 'Você está se candidatando para:',
                                  fontSize: 13,
                                  color: AppColor.neutral1,
                                ),
                                const SizedBox(height: 6),
                                TextAppComponent(
                                  value: job.cargo ?? '',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: AppFont.UnimedSlab,
                                  color: AppColor.pantone7722C,
                                ),
                                TextAppComponent(
                                  value:
                                      '${job.area ?? ''} • ${job.setor ?? ''}',
                                  fontSize: 13,
                                  color: AppColor.pantone348C,
                                  fontWeight: FontWeight.w600,
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    TextAppComponent(
                                      value: 'Seu perfil profissional',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: AppFont.UnimedSlab,
                                      color: AppColor.pantone348C,
                                    ),
                                    InkWell(
                                      onTap: () => Get.toNamed(
                                        RoutesApp
                                            .JOBPORTAL_PROFILE_PERSONAL_FORM,
                                      ),
                                      child: TextAppComponent(
                                        value: 'Editar',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColor.pantone348C,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _buildProfileSummary(),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColor.highlight6.withAlpha(60),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: TextAppComponent(
                                    value:
                                        'Este mesmo perfil profissional será usado em suas próximas candidaturas, sem necessidade de preencher tudo novamente.',
                                    fontSize: 12,
                                    color: AppColor.pantone7722C,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border(
                              top: BorderSide(color: AppColor.neutral3),
                            ),
                          ),
                          child: SafeArea(
                            top: false,
                            child: SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: Obx(
                                () => ButtonAppComponent(
                                  label: 'Confirmar candidatura',
                                  padding: const EdgeInsets.all(0),
                                  onPressed:
                                      controller.isConfirmingApplication.value
                                      ? null
                                      : controller.confirmApplication,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSummary() {
    return ValueListenableBuilder(
      valueListenable: controller.careerProfile,
      builder: (context, profile, __) {
        if (profile == null) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColor.neutral3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextAppComponent(
                value: profile.nomeCompleto ?? '',
                fontWeight: FontWeight.w700,
                color: AppColor.pantone7722C,
                fontSize: 14,
              ),
              TextAppComponent(
                value: '${profile.email ?? ''} • ${profile.telefone ?? ''}',
                fontSize: 12,
                color: AppColor.neutral1,
              ),
              if ((profile.resumoProfissional ?? '').isNotEmpty) ...[
                const SizedBox(height: 8),
                TextAppComponent(
                  value: profile.resumoProfissional!,
                  fontSize: 12,
                  color: AppColor.neutral1,
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 6,
                children: [
                  _countTag('${profile.experiencias.length}', 'experiência(s)'),
                  _countTag('${profile.formacoes.length}', 'formação(ões)'),
                  _countTag('${profile.cursos.length}', 'curso(s)'),
                  _countTag('${profile.competencias.length}', 'competência(s)'),
                  _countTag('${profile.idiomas.length}', 'idioma(s)'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _countTag(String value, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextAppComponent(
          value: value,
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColor.pantone348C,
        ),
        const SizedBox(width: 4),
        TextAppComponent(value: label, fontSize: 12, color: AppColor.neutral1),
      ],
    );
  }
}
