import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../data/models/collaborator/classified.model.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/classifieds.controller.dart';
import 'components/classified_card.component.dart';

class ClassifiedsPage extends GetView<ClassifiedsController> {
  const ClassifiedsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Classificados',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColor.pantone348C,
        foregroundColor: Colors.white,
        onPressed: controller.newAd,
        icon: const Icon(Icons.add),
        label: const Text('Anunciar'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _tabs(),
            Expanded(
              child: Obx(
                () => IndexedStack(
                  index: controller.tabIndex.value,
                  children: [_ads(), _myAds()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
          child: Row(children: [_tab('Anúncios', 0), _tab('Meus anúncios', 1)]),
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

  // ------------------------------------------------------------ anúncios

  Widget _ads() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: InputTextAppComponent(
            hintText: 'Buscar anúncios',
            prefixIconData: Icons.search,
            accentColor: AppColor.pantone348C,
            showConfirmation: false,
            showError: false,
            onChanged: controller.onSearchChanged,
            onSubmitted: controller.onSearchChanged,
          ),
        ),
        _categories(),
        Expanded(
          child: _list(
            items: controller.ads,
            isLoading: controller.isLoadingAds,
            isLoadingMore: controller.isLoadingMoreAds,
            error: controller.errorAds,
            onRefresh: controller.loadAds,
            onLoadMore: controller.loadMoreAds,
            emptyMessage: 'Nenhum anúncio encontrado.',
            showStatus: false,
          ),
        ),
      ],
    );
  }

  Widget _categories() {
    return Obx(() {
      if (controller.categories.isEmpty) return const SizedBox.shrink();
      final selectedCode = controller.selectedCategory.value;
      return SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          itemCount: controller.categories.length + 1,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, index) {
            final ClassifiedCategoryModel? category = index == 0
                ? null
                : controller.categories[index - 1];
            final selected = category?.code == selectedCode;
            return ChoiceChip(
              label: Text(category?.description ?? 'Todas'),
              selected: selected,
              showCheckmark: false,
              selectedColor: AppColor.pantone348C,
              backgroundColor: Colors.white,
              side: BorderSide(
                color: selected ? AppColor.pantone348C : AppColor.neutral3,
              ),
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColor.pantone7722C,
              ),
              onSelected: (_) => category == null
                  ? (selectedCode == null
                        ? null
                        : controller.selectCategory(selectedCode))
                  : controller.selectCategory(category.code),
            );
          },
        ),
      );
    });
  }

  // ------------------------------------------------------------ meus

  Widget _myAds() {
    return Column(
      children: [
        const SizedBox(height: 8),
        Expanded(
          child: _list(
            items: controller.myAds,
            isLoading: controller.isLoadingMyAds,
            isLoadingMore: controller.isLoadingMoreMyAds,
            error: controller.errorMyAds,
            onRefresh: controller.loadMyAds,
            onLoadMore: controller.loadMoreMyAds,
            emptyMessage:
                'Você ainda não tem anúncios. Toque em "Anunciar" para criar o primeiro.',
            showStatus: true,
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ lista

  Widget _list({
    required RxList<ClassifiedSummaryModel> items,
    required RxBool isLoading,
    required RxBool isLoadingMore,
    required RxBool error,
    required Future<void> Function() onRefresh,
    required Future<void> Function() onLoadMore,
    required String emptyMessage,
    required bool showStatus,
  }) {
    return RefreshIndicator(
      color: AppColor.primary,
      onRefresh: onRefresh,
      child: Obx(() {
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
        if (isLoading.value && items.isEmpty) {
          return const Center(child: ProgressAppComponent());
        }
        if (items.isEmpty) {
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
            // Espaço extra no fim para o botão "Anunciar" não cobrir o último card.
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
            itemCount: items.length + (isLoadingMore.value ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index >= items.length) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: ProgressAppComponent()),
                );
              }
              final item = items[index];
              return ClassifiedCardComponent(
                data: item,
                showStatus: showStatus,
                onTap: () => controller.openDetail(item.id!),
              );
            },
          ),
        );
      }),
    );
  }
}
