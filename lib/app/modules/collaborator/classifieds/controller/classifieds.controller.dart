import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/models/collaborator/classified.model.dart';
import '../../../../data/repository/collaborator/classifieds.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../../routers/app_routers.dart';
import '../../../../config/colors/colors.dart';
import '../../../utils/components/alerts/popup_double_app.component.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../view/components/classified_detail.sheet.dart';

/// Lista de anúncios aprovados ("Anúncios") e anúncios do próprio usuário
/// ("Meus anúncios"), com busca, filtro por categoria e paginação infinita.
class ClassifiedsController extends GetxController {
  final ClassifiedsRepository repo = ClassifiedsRepository();

  static const int _pageSize = 10;

  final RxInt tabIndex = 0.obs;
  final RxList<ClassifiedCategoryModel> categories =
      <ClassifiedCategoryModel>[].obs;
  final RxnString selectedCategory = RxnString();
  String _search = '';
  Timer? _debounce;

  final RxList<ClassifiedSummaryModel> ads = <ClassifiedSummaryModel>[].obs;
  final RxBool isLoadingAds = false.obs;
  final RxBool isLoadingMoreAds = false.obs;
  final RxBool errorAds = false.obs;
  int _pageAds = 0;
  bool _lastAds = false;

  final RxList<ClassifiedSummaryModel> myAds = <ClassifiedSummaryModel>[].obs;
  final RxBool isLoadingMyAds = false.obs;
  final RxBool isLoadingMoreMyAds = false.obs;
  final RxBool errorMyAds = false.obs;
  int _pageMyAds = 0;
  bool _lastMyAds = false;

  /// As fotos exigem o token, então são baixadas como bytes; o cache evita
  /// baixar de novo a mesma foto ao rolar a lista ou abrir o detalhe.
  final Map<String, Future<Uint8List?>> _photoCache = {};

  @override
  void onInit() {
    super.onInit();
    loadCategories();
    loadAds();
    loadMyAds();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  Future<Uint8List?> photoBytes(String url) {
    return _photoCache.putIfAbsent(url, () async {
      final bytes = await repo.getPhoto(url);
      // Não guarda falhas: na próxima exibição tenta de novo.
      if (bytes == null) _photoCache.remove(url);
      return bytes;
    });
  }

  Future<void> loadCategories() async {
    final Response res = await repo.getCategories();
    await AuthStatusCode.getStatus(res, (_) {
      if (res.body is List) {
        categories.value = (res.body as List)
            .map(
              (e) => ClassifiedCategoryModel.fromJson(
                Map<String, dynamic>.from(e),
              ),
            )
            .toList();
      }
    }, (e) => print(e));
  }

  // ---------------------------------------------------------------- anúncios

  Future<void> loadAds() => _loadAdsPage(0);

  Future<void> loadMoreAds() async {
    if (_lastAds || isLoadingAds.value || isLoadingMoreAds.value) return;
    await _loadAdsPage(_pageAds + 1);
  }

  Future<void> _loadAdsPage(int page) async {
    final first = page == 0;
    first ? isLoadingAds.value = true : isLoadingMoreAds.value = true;
    if (first) errorAds.value = false;

    try {
      final Response res = await repo.getClassifieds(
        page: page,
        size: _pageSize,
        category: selectedCategory.value,
        search: _search,
        skipLoading: true,
      );
      await AuthStatusCode.getStatus(
        res,
        (_) {
          final items = _parseSummaries(res.body);
          first ? ads.value = items : ads.addAll(items);
          _pageAds = page;
          _lastAds = _isLast(res.body, page);
        },
        (e) {
          if (first) errorAds.value = true;
        },
      );
    } catch (e) {
      if (first) errorAds.value = true;
    } finally {
      isLoadingAds.value = false;
      isLoadingMoreAds.value = false;
    }
  }

  void onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (value.trim() == _search) return;
      _search = value.trim();
      loadAds();
    });
  }

  void selectCategory(String? code) {
    selectedCategory.value = selectedCategory.value == code ? null : code;
    loadAds();
  }

  // ---------------------------------------------------------------- meus

  Future<void> loadMyAds() => _loadMyAdsPage(0);

  Future<void> loadMoreMyAds() async {
    if (_lastMyAds || isLoadingMyAds.value || isLoadingMoreMyAds.value) return;
    await _loadMyAdsPage(_pageMyAds + 1);
  }

  Future<void> _loadMyAdsPage(int page) async {
    final first = page == 0;
    first ? isLoadingMyAds.value = true : isLoadingMoreMyAds.value = true;
    if (first) errorMyAds.value = false;

    try {
      final Response res = await repo.getMyClassifieds(
        page: page,
        size: _pageSize,
        skipLoading: true,
      );
      await AuthStatusCode.getStatus(
        res,
        (_) {
          final items = _parseSummaries(res.body);
          first ? myAds.value = items : myAds.addAll(items);
          _pageMyAds = page;
          _lastMyAds = _isLast(res.body, page);
        },
        (e) {
          if (first) errorMyAds.value = true;
        },
      );
    } catch (e) {
      if (first) errorMyAds.value = true;
    } finally {
      isLoadingMyAds.value = false;
      isLoadingMoreMyAds.value = false;
    }
  }

  // ---------------------------------------------------------------- ações

  /// Carrega o detalhe e abre o modal do anúncio.
  Future<void> openDetail(int id) async {
    final Response res = await repo.getClassified(id);
    ClassifiedModel? detail;
    await AuthStatusCode.getStatus(res, (_) {
      detail = ClassifiedModel.fromJson(Map<String, dynamic>.from(res.body));
    }, (e) => _snack('$e'));

    if (detail == null) return;
    await showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ClassifiedDetailSheet(data: detail!, controller: this),
    );
  }

  Future<void> newAd() => _openForm(null);

  Future<void> editAd(ClassifiedModel data) => _openForm(data);

  Future<void> _openForm(ClassifiedModel? data) async {
    final saved = await Get.toNamed(RoutesApp.CLASSIFIEDS_FORM, arguments: data);
    if (saved == true) {
      tabIndex.value = 1;
      _snack(
        'Anúncio enviado para análise! Ele será publicado após a aprovação.',
      );
      _reload();
    }
  }

  Future<void> closeAd(ClassifiedModel data) async {
    final ok = await _confirm(
      title: 'Encerrar anúncio',
      message:
          'O anúncio "${data.title}" deixará de aparecer para os colegas. '
          'Use esta opção quando vender ou desistir da venda.',
      action: 'Encerrar',
    );
    if (!ok) return;

    final Response res = await repo.closeClassified(data.id!);
    await AuthStatusCode.getStatus(res, (_) {
      Get.back();
      _snack('Anúncio encerrado.');
      _reload();
    }, (e) => _snack('$e'));
  }

  Future<void> deleteAd(ClassifiedModel data) async {
    final ok = await _confirm(
      title: 'Excluir anúncio',
      message: 'Tem certeza que deseja excluir "${data.title}"?',
      action: 'Excluir',
      destructive: true,
    );
    if (!ok) return;

    final Response res = await repo.deleteClassified(data.id!);
    await AuthStatusCode.getStatus(res, (_) {
      Get.back();
      _snack('Anúncio excluído.');
      _reload();
    }, (e) => _snack('$e'));
  }

  // ---------------------------------------------------------------- helpers

  void _reload() {
    loadAds();
    loadMyAds();
  }

  /// Confirmação no padrão do app ([PopupDoubleAppComponent]): "Cancelar" à
  /// esquerda e a ação preenchida à direita ([destructive] usa a cor de perigo).
  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
    bool destructive = false,
  }) async {
    var confirmed = false;
    final actionColor = destructive ? AppColor.danger : AppColor.pantone348C;
    await PopupDoubleAppComponent.show(
      Get.context!,
      imageUrl: '',
      titleText: title,
      contentText: message,
      titleButton1: 'Cancelar',
      titleButton2: action,
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.neutral1,
      fontSizeTitle: 18,
      textColorBtn1: AppColor.pantone348C,
      borderColorBtn1: AppColor.pantone348C,
      borderColorBtn2: actionColor,
      backgroundColorBtn2: actionColor,
      textColorBtn2: Colors.white,
      onPressedBtn2: () => confirmed = true,
    );
    return confirmed;
  }

  void _snack(String text) {
    SnackbarAppComponent.show(Get.context!, text: text);
  }

  List<ClassifiedSummaryModel> _parseSummaries(dynamic body) {
    final raw = body is Map ? body['content'] : null;
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map(
          (e) => ClassifiedSummaryModel.fromJson(Map<String, dynamic>.from(e)),
        )
        .toList();
  }

  bool _isLast(dynamic body, int page) {
    if (body is! Map) return true;
    final totalPages = body['totalPages'];
    return totalPages is! int || page + 1 >= totalPages;
  }
}
