import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'colleague_list.controller.dart';

/// Tela "Buscar colegas": busca por nome com debounce de 500 ms.
class ColleaguesSearchController extends ColleagueListController {
  ColleaguesSearchController({super.repository});

  static const Duration debounce = Duration(milliseconds: 500);

  final TextEditingController searchController = TextEditingController();
  final RxString search = ''.obs;
  Timer? _debounce;

  @override
  void onReady() {
    super.onReady();
    loadFirstPage();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    searchController.dispose();
    super.onClose();
  }

  @override
  Future<Response> fetchPage(int page) => repo.search(
    search: search.value,
    page: page,
    size: ColleagueListController.pageSize,
  );

  void onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(debounce, () => applySearch(value));
  }

  Future<void> applySearch(String value) async {
    _debounce?.cancel();
    final term = value.trim();
    if (term == search.value && items.isNotEmpty) return;
    search.value = term;
    await loadFirstPage();
  }

  void clearSearch() {
    searchController.clear();
    applySearch('');
  }
}
