import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/jobportal/future_opportunity_interest.model.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/locked_feature_overlay.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../../../utils/extensions/date_time_extensions.dart';
import '../controller/jobportal.controller.dart';
import '../enums/interest_type.enum.dart';

class FutureOpportunitiesPage extends GetView<JobPortalController> {
  const FutureOpportunitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Oportunidades que me interessam',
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
              onRefresh: controller.loadFutureOpportunities,
              child: Obx(() {
                if (controller.isLoadingFutureOpportunities.value) {
                  return const Center(child: ProgressAppComponent());
                }

                return ValueListenableBuilder(
                  valueListenable: controller.futureOpportunities,
                  builder: (context, List<FutureOpportunityInterestModel> list, __) {
                    if (list.isEmpty) {
                      return ListView(
                        children: [
                          const SizedBox(height: 60),
                          InfoListClearAppComponent(
                            message:
                                'Você ainda não demonstrou interesse em futuras oportunidades.',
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
                        final date = DateTime.tryParse(item.data);

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColor.neutral3),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColor.pantone348C.withAlpha(20),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  item.tipo == InterestTypeEnum.vaga
                                      ? Icons.work_outline
                                      : Icons.explore_outlined,
                                  color: AppColor.pantone348C,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextAppComponent(
                                      value: item.titulo,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: AppFont.UnimedSlab,
                                      color: AppColor.pantone7722C,
                                      fontSize: 14,
                                    ),
                                    TextAppComponent(
                                      value:
                                          '${item.tipo.label}${date != null ? ' • ${date.formatDatePT()}' : ''}',
                                      fontSize: 12,
                                      color: AppColor.neutral1,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => controller
                                    .removeFutureOpportunityInterest(item.id),
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: AppColor.danger,
                                  size: 20,
                                ),
                              ),
                            ],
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
