import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/jobportal/job_application.model.dart';
import '../../../utils/components/locked_feature_overlay.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../../../utils/extensions/date_time_extensions.dart';
import '../controller/jobportal.controller.dart';
import 'components/application_status_badge.component.dart';
import 'components/application_timeline.component.dart';

class ApplicationDetailsPage extends GetView<JobPortalController> {
  const ApplicationDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Detalhes da candidatura',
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
              isLoading: controller.isLoadingApplicationDetails.value,
              child: SafeArea(
                child: ValueListenableBuilder(
                  valueListenable: controller.selectedApplication,
                  builder: (context, JobApplicationModel? application, __) {
                    if (application == null) return const SizedBox.shrink();

                    final date = DateTime.tryParse(application.dataCandidatura);

                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextAppComponent(
                                  value: application.job.cargo ?? '',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: AppFont.UnimedSlab,
                                  color: AppColor.pantone7722C,
                                ),
                              ),
                              ApplicationStatusBadgeComponent(
                                status: application.status,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          TextAppComponent(
                            value:
                                '${application.job.area ?? ''} • ${application.job.setor ?? ''}',
                            fontSize: 13,
                            color: AppColor.pantone348C,
                            fontWeight: FontWeight.w600,
                          ),
                          const SizedBox(height: 16),
                          if (date != null)
                            _infoRow(
                              'Data da candidatura',
                              date.formatDatePT(),
                            ),
                          if (application.curriculoEnviadoResumo != null)
                            _infoRow(
                              'Currículo enviado',
                              application.curriculoEnviadoResumo!,
                            ),
                          const SizedBox(height: 20),
                          TextAppComponent(
                            value: 'Acompanhamento do processo',
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            fontFamily: AppFont.UnimedSlab,
                            color: AppColor.pantone348C,
                          ),
                          const SizedBox(height: 14),
                          ApplicationTimelineComponent(
                            timeline: application.timeline,
                          ),
                          if (application.feedback != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColor.highlight6.withAlpha(60),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextAppComponent(
                                    value: 'Feedback do processo',
                                    fontWeight: FontWeight.w800,
                                    color: AppColor.pantone7722C,
                                    fontSize: 14,
                                  ),
                                  const SizedBox(height: 6),
                                  TextAppComponent(
                                    value: application.feedback!.motivo.label,
                                    fontSize: 13,
                                    color: AppColor.neutral1,
                                  ),
                                  if (application.feedback!.mensagemAdicional !=
                                          null &&
                                      application
                                          .feedback!
                                          .mensagemAdicional!
                                          .isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    TextAppComponent(
                                      value: application
                                          .feedback!
                                          .mensagemAdicional!,
                                      fontSize: 13,
                                      color: AppColor.pantone348C,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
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

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: TextAppComponent(
              value: label,
              fontSize: 12,
              color: AppColor.neutral1,
            ),
          ),
          Expanded(
            child: TextAppComponent(
              value: value,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColor.pantone7722C,
            ),
          ),
        ],
      ),
    );
  }
}
