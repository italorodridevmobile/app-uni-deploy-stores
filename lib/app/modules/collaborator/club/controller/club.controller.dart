import 'package:app_colabora_unimedjp/app/data/repository/collaborator/uni_club.repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/models/collaborator/item_club.model.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../../services/player.services.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../../../utils/components/toolbars/filter_search.dart';

class ClubController extends GetxController {
  final UniClubRepository repo = UniClubRepository();
  final PlayerService playerService = Get.find<PlayerService>();
  final ValueNotifier<List<CategoryClubModel>> listCategories =
      ValueNotifier<List<CategoryClubModel>>([]);
  final ValueNotifier<List<EnterpriseClubModel>> listEnterprises =
      ValueNotifier<List<EnterpriseClubModel>>([]);
  final ValueNotifier<String> selectedCategory = ValueNotifier<String>('all');
  final ValueNotifier<List<FilterItem>> categoriesFilter = ValueNotifier([]);
  final RxBool isLoading = false.obs;
  List<EnterpriseClubModel> _allEnterprises = [];

  @override
  void onReady() async {
    await loadDataClub();
    super.onReady();
  }

  loadDataClub() async {
    listEnterprises.value = [];
    _allEnterprises = [];
    listCategories.value = [];
    categoriesFilter.value = [];
    selectedCategory.value = 'all';
    Response res = await repo.getEnterprises();
    await AuthStatusCode.getStatus(
      res,
      (success) {
        if (res.body != null) {
          final seen = <String>{};
          _allEnterprises = [
            for (var i in res.body)
              if (seen.add(_dedupeKey(EnterpriseClubModel.fromJson(i))))
                EnterpriseClubModel.fromJson(i),
          ];
          parseCategory();
          filterByCategory();
        }
      },
      (error) async {
        await SnackbarAppComponent.show(Get.context!, text: error);
      },
    );
  }

  String _dedupeKey(EnterpriseClubModel e) => e.id != null
      ? 'id:${e.id}'
      : '${e.nome.trim().toLowerCase()}|${e.categoria?.trim().toLowerCase()}';

  void parseCategory() {
    final grouped = <String, List<EnterpriseClubModel>>{};
    for (final enterprise in _allEnterprises) {
      final nome = enterprise.categoria?.trim() ?? '';
      if (nome.isEmpty) continue;
      grouped.putIfAbsent(nome, () => []).add(enterprise);
    }

    final categories =
        grouped.entries
            .map((e) => CategoryClubModel(nome: e.key, empresas: e.value))
            .toList()
          ..sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));

    listCategories.value = categories;
    categoriesFilter.value = categories
        .map((el) => FilterItem(label: el.nome, value: el.nome))
        .toList();
  }

  void filterByCategory() {
    if (selectedCategory.value == 'all') {
      listEnterprises.value = List.of(_allEnterprises);
      return;
    }

    final category = listCategories.value.firstWhereOrNull(
      (c) => c.nome == selectedCategory.value,
    );

    listEnterprises.value = category?.empresas ?? [];
  }

  void setLoading(bool value) {
    isLoading.value = value;
  }
}
