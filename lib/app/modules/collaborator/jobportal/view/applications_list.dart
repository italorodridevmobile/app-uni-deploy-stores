import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/jobportal/job_application.model.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/locked_feature_overlay.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../../../utils/extensions/date_time_extensions.dart';
import '../controller/jobportal.controller.dart';
import 'components/application_status_badge.component.dart';

class ApplicationsListPage extends GetView<JobPortalController> {
  const ApplicationsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Minhas Candidaturas',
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
          child: SafeArea(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: controller.loadApplications,
              child: Obx(() {
                if (controller.errorApplications.value) {
                  return ListView(
                    children: [
                      SizedBox(
                        height: 400,
                        child: ErrorScreen(
                          tryAgainFunction: controller.loadApplications,
                        ),
                      ),
                    ],
                  );
                }

                if (controller.isLoadingApplications.value) {
                  return const Center(child: ProgressAppComponent());
                }

                return ValueListenableBuilder(
                  valueListenable: controller.applications,
                  builder: (context, List<JobApplicationModel> list, __) {
                    if (list.isEmpty) {
                      return ListView(
                        children: [
                          const SizedBox(height: 60),
                          InfoListClearAppComponent(
                            message: 'Você ainda não possui candidaturas.',
                          ),
                        ],
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = list[index];
                        final date = DateTime.tryParse(item.dataCandidatura);

                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            controller.loadApplicationDetails(item.id);
                            Get.toNamed(
                              RoutesApp.JOBPORTAL_APPLICATION_DETAILS,
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColor.neutral3),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextAppComponent(
                                        value: item.job.cargo ?? '',
                                        fontWeight: FontWeight.w800,
                                        fontFamily: AppFont.UnimedSlab,
                                        color: AppColor.pantone7722C,
                                        fontSize: 15,
                                      ),
                                    ),
                                    ApplicationStatusBadgeComponent(
                                      status: item.status,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                TextAppComponent(
                                  value: item.job.area ?? '',
                                  fontSize: 12,
                                  color: AppColor.pantone348C,
                                  fontWeight: FontWeight.w600,
                                ),
                                if (date != null) ...[
                                  const SizedBox(height: 8),
                                  TextAppComponent(
                                    value:
                                        'Candidatura em ${date.formatDatePT()}',
                                    fontSize: 12,
                                    color: AppColor.neutral1,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
