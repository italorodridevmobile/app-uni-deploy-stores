import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../utils/components/alerts/error_screen.dart';
import '../../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../../utils/components/alerts/snackbar_app.component.dart';
import '../../controller/colleague_list.controller.dart';
import '../colleague_navigation.dart';
import 'colleague_tile.component.dart';

/// Lista paginada de colegas com scroll infinito, vazio, erro e loading.
class ColleagueListViewComponent extends StatelessWidget {
  const ColleagueListViewComponent({
    super.key,
    required this.controller,
    required this.emptyMessage,
  });

  final ColleagueListController controller;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.items;

      if (controller.loadingFirst.value && items.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(color: AppColor.pantone348C),
        );
      }
      if (controller.error.value != null && items.isEmpty) {
        return ErrorScreen(
          title: controller.error.value!,
          tryAgainFunction: controller.loadFirstPage,
        );
      }
      if (items.isEmpty) {
        return ListView(
          children: [
            const SizedBox(height: 40),
            InfoListClearAppComponent(message: emptyMessage),
          ],
        );
      }

      final pending = controller.pendingFollow;
      final showLoader = controller.loadingMore.value;

      return NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          final metrics = notification.metrics;
          if (metrics.axis == Axis.vertical &&
              metrics.pixels >= metrics.maxScrollExtent - 200) {
            controller.loadMore();
          }
          return false;
        },
        child: RefreshIndicator(
          color: AppColor.pantone348C,
          onRefresh: controller.loadFirstPage,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: items.length + (showLoader ? 1 : 0),
            separatorBuilder: (_, __) =>
                const Divider(height: 1, indent: 78, color: AppColor.neutral3),
            itemBuilder: (context, index) {
              if (index >= items.length) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColor.pantone348C,
                    ),
                  ),
                );
              }
              final colleague = items[index];
              return ColleagueTileComponent(
                colleague: colleague,
                followPending: pending.contains(colleague.userId),
                onTap: () => ColleagueNavigation.openProfile(
                  colleague.me ? null : colleague.userId,
                ),
                onToggleFollow: () async {
                  final ok = await controller.toggleFollow(colleague);
                  if (!ok && context.mounted) {
                    SnackbarAppComponent.show(
                      context,
                      text: 'Não foi possível atualizar. Tente novamente.',
                    );
                  }
                },
              );
            },
          ),
        ),
      );
    });
  }
}
