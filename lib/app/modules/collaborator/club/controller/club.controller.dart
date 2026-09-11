import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../data/keys/shared_preferences.keys.dart';
import '../../../../data/models/collaborator/item_club.model.dart';
import '../../../../data/repository/collaborator/library.repository.dart';
import '../../../../services/player.services.dart';
import '../../../utils/components/toolbars/filter_search.dart';

class ClubController extends GetxController {
  final LibraryRepository repo = LibraryRepository();
  final PlayerService playerService = Get.find<PlayerService>();
  final ValueNotifier<List<CategoryClubModel>> listCategories =
      ValueNotifier<List<CategoryClubModel>>([]);
  final ValueNotifier<List<EnterpriseClubModel>> listEnterprises =
      ValueNotifier<List<EnterpriseClubModel>>([]);
  final ValueNotifier<String> selectedCategory = ValueNotifier<String>('all');
  final ValueNotifier<List<FilterItem>> categoriesFilter = ValueNotifier([]);
  RxBool isVisibleMentalmed = false.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    isVisible();
    super.onInit();
  }

  @override
  void onReady() async {
    await loadData();
    super.onReady();
  }

  isVisible() async {
    SharedPreferences sp = await SharedPreferences.getInstance();
    bool res = sp.getBool(MENTALMED_VIEW_KEY) ?? false;
    isVisibleMentalmed.value = res;
  }

  Future<void> loadData() async {
    try {
      setLoading(true);

      final jsonString = await loadJsonFromAssets();
      final categories = parseCategory(jsonString);

      listCategories.value = categories;

      categoriesFilter.value = categories
          .map((el) => FilterItem(label: el.nome, value: el.nome))
          .toList();

      listEnterprises.value = categories.expand((c) => c.empresas).toList();
    } catch (e) {
      debugPrint('Erro ao carregar dados: $e');
    } finally {
      setLoading(false);
    }
  }

  List<CategoryClubModel> parseCategory(String jsonString) {
    final data = json.decode(jsonString);

    var res = (data['categorias'] as List)
        .map((e) => CategoryClubModel.fromJson(e))
        .toList();
    return res;
  }

  Future<String> loadJsonFromAssets() async {
    return await rootBundle.loadString('assets/data/data_club.json');
  }

  void filterByCategory() {
    if (selectedCategory.value == 'all') {
      listEnterprises.value = listCategories.value
          .expand((c) => c.empresas)
          .toList();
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
