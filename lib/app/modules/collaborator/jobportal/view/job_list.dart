import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../data/models/jobportal/internal_job.model.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/locked_feature_overlay.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';
import 'components/job_card.component.dart';
import 'components/job_filter_sheet.component.dart';

class JobListPage extends GetView<JobPortalController> {
  const JobListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Vagas internas',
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
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: InputTextAppComponent(
                          hintText: 'Buscar por cargo, área ou palavra-chave',
                          prefixIconData: Icons.search,
                          accentColor: AppColor.pantone348C,
                          showConfirmation: false,
                          showError: false,
                          onChanged: controller.searchJobs,
                          onSubmitted: controller.searchJobs,
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          builder: (context) =>
                              JobFilterSheetComponent(controller: controller),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColor.pantone348C,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.tune,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColor.primary,
                    onRefresh: controller.loadJobs,
                    child: Obx(() {
                      if (controller.errorJobs.value) {
                        return ListView(
                          children: [
                            SizedBox(
                              height: 400,
                              child: ErrorScreen(
                                tryAgainFunction: controller.loadJobs,
                              ),
                            ),
                          ],
                        );
                      }

                      if (controller.isLoadingJobs.value) {
                        return const Center(child: ProgressAppComponent());
                      }

                      return ValueListenableBuilder(
                        valueListenable: controller.filteredJobs,
                        builder: (context, List<InternalJobModel> list, __) {
                          if (list.isEmpty) {
                            return ListView(
                              children: [
                                const SizedBox(height: 60),
                                InfoListClearAppComponent(
                                  message:
                                      'Nenhuma vaga disponível no momento.',
                                ),
                              ],
                            );
                          }

                          return ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                            itemCount: list.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final job = list[index];
                              return JobCardComponent(
                                data: job,
                                onTap: () {
                                  controller.loadJobDetails(job.id!);
                                  Get.toNamed(RoutesApp.JOBPORTAL_JOB_DETAILS);
                                },
                              );
                            },
                          );
                        },
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
