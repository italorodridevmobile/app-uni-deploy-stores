import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/food_donations.controller.dart';
import 'components/campaign_card.component.dart';
import 'components/donation_card.component.dart';

class FoodDonationsPage extends GetView<FoodDonationsController> {
  const FoodDonationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Campanhas solidárias',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _pointsHeader(),
            _tabs(),
            Expanded(
              child: Obx(
                () => IndexedStack(
                  index: controller.tabIndex.value,
                  children: [_campaigns(), _donations()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pointsHeader() {
    return Obx(() {
      final points = controller.points.value;
      if (points == null) return const SizedBox.shrink();
      return Container(
        margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColor.highlight8,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.volunteer_activism_outlined,
              color: AppColor.pantone348C,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextAppComponent(
                    value: '${points.totalPointsEarned} pontos ganhos doando',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColor.pantone7722C,
                  ),
                  const SizedBox(height: 2),
                  TextAppComponent(
                    value:
                        '${points.confirmedDonations} confirmada(s) · '
                        '${points.pendingDonations} aguardando entrega',
                    fontSize: 12,
                    color: AppColor.neutral1,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _tabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Obx(
        () => Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColor.neutral4,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [_tab('Campanhas', 0), _tab('Minhas doações', 1)],
          ),
        ),
      ),
    );
  }

  Widget _tab(String label, int index) {
    final selected = controller.tabIndex.value == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => controller.tabIndex.value = index,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColor.pantone348C : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: TextAppComponent(
            value: label,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColor.pantone7722C,
          ),
        ),
      ),
    );
  }

  Widget _campaigns() {
    return _list(
      length: () => controller.campaigns.length,
      isLoading: controller.isLoadingCampaigns,
      isLoadingMore: controller.isLoadingMoreCampaigns,
      error: controller.errorCampaigns,
      onRefresh: () async {
        controller.loadPoints();
        await controller.loadCampaigns();
      },
      onLoadMore: controller.loadMoreCampaigns,
      emptyMessage: 'Nenhuma campanha de doação aberta no momento.',
      itemBuilder: (index) {
        final item = controller.campaigns[index];
        return CampaignCardComponent(
          data: item,
          onTap: () => controller.openCampaign(item),
        );
      },
    );
  }

  Widget _donations() {
    return _list(
      length: () => controller.donations.length,
      isLoading: controller.isLoadingDonations,
      isLoadingMore: controller.isLoadingMoreDonations,
      error: controller.errorDonations,
      onRefresh: () async {
        controller.loadPoints();
        await controller.loadDonations();
      },
      onLoadMore: controller.loadMoreDonations,
      emptyMessage:
          'Você ainda não fez doações. Escolha uma campanha para começar.',
      itemBuilder: (index) {
        final item = controller.donations[index];
        return DonationCardComponent(
          data: item,
          onTap: () => controller.openDonation(item.id!),
        );
      },
    );
  }

  Widget _list({
    required int Function() length,
    required RxBool isLoading,
    required RxBool isLoadingMore,
    required RxBool error,
    required Future<void> Function() onRefresh,
    required Future<void> Function() onLoadMore,
    required String emptyMessage,
    required Widget Function(int index) itemBuilder,
  }) {
    return RefreshIndicator(
      color: AppColor.primary,
      onRefresh: onRefresh,
      child: Obx(() {
        final count = length();
        if (error.value) {
          return ListView(
            children: [
              SizedBox(
                height: 400,
                child: ErrorScreen(tryAgainFunction: onRefresh),
              ),
            ],
          );
        }
        if (isLoading.value && count == 0) {
          return const Center(child: ProgressAppComponent());
        }
        if (count == 0) {
          return ListView(
            children: [
              const SizedBox(height: 60),
              InfoListClearAppComponent(message: emptyMessage),
            ],
          );
        }

        return NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
              onLoadMore();
            }
            return false;
          },
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: count + (isLoadingMore.value ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index >= count) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: ProgressAppComponent()),
                );
              }
              return itemBuilder(index);
            },
          ),
        );
      }),
    );
  }
}
