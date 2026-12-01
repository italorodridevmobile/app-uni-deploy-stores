import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/colleagues_search.controller.dart';
import 'colleague_navigation.dart';
import 'components/colleague_list_view.component.dart';

/// Buscar colegas pelo nome e seguir.
class ColleaguesSearchPage extends GetView<ColleaguesSearchController> {
  const ColleaguesSearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Colegas',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(child: _searchField()),
                  IconButton.filledTonal(
                    tooltip: 'Meu perfil',
                    onPressed: () => ColleagueNavigation.openProfile(null),
                    icon: const Icon(Icons.person_outline, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Obx(
                () => ColleagueListViewComponent(
                  controller: controller,
                  emptyMessage: controller.search.value.isEmpty
                      ? 'Nenhum colega encontrado.'
                      : 'Nenhum colega encontrado para "${controller.search.value}".',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchField() {
    return Obx(() {
      final hasText = controller.search.value.isNotEmpty;
      return TextField(
        controller: controller.searchController,
        onChanged: controller.onSearchChanged,
        onSubmitted: controller.applySearch,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Buscar colega pelo nome',
          prefixIcon: const Icon(Icons.search, color: AppColor.neutral1),
          suffixIcon: hasText
              ? IconButton(
                  tooltip: 'Limpar',
                  onPressed: controller.clearSearch,
                  icon: const Icon(Icons.close, color: AppColor.neutral1),
                )
              : null,
          filled: true,
          fillColor: AppColor.neutral4,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      );
    });
  }
}
