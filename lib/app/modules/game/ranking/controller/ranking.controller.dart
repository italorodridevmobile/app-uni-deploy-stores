import 'dart:math';
import 'package:app_colabora_unimedjp/app/data/repository/game/ranking.repository.dart';
import 'package:app_colabora_unimedjp/app/data/repository/collaborator/sectors.repository.dart';
import 'package:app_colabora_unimedjp/app/data/utils/statuscode_validator.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/dropdown_app.component.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../data/models/game/ranking.model.dart';

class RankingController extends GetxController
    with GetTickerProviderStateMixin {
  RankingRepository repo = RankingRepository();
  SectorsRepository repoSectors = SectorsRepository();

  final Rx<bool> loadingSectorsList = Rx(true);

  final Rx<String?> errorMessageLoadSectors = Rx(null);
  final Rx<String?> errorMessageLoadColaborators = Rx(null);
  final Rx<String?> errorMessageLoadRankingSectors = Rx(null);

  List<MenuItemData<String>> listSetors = [];
  final Rx<String> selectedFilterSector = Rx("Todos setores");
  final RxInt selectedFilterRanking = 0.obs;
  final RxBool showList = false.obs;
  late Animation<double> animation;
  late AnimationController controllerAnimation;

  final RxList<PositionRankingIndividualModel> rankingIndividual =
      <PositionRankingIndividualModel>[].obs;
  final RxList<PositionRankingSectorModel> rankingSector =
      <PositionRankingSectorModel>[].obs;

  // Paginação por rolagem infinita (mesma ideia da tela de feed).
  static const int _pageSize = 20;

  int _individualPage = 0;
  bool _individualIsLast = false;
  final RxBool loadingMoreIndividual = false.obs;

  int _sectorPage = 0;
  bool _sectorIsLast = false;
  final RxBool loadingMoreSectors = false.obs;

  @override
  void onInit() {
    loadAnimation();
    super.onInit();
  }

  @override
  void onReady() {
    loadAllData();
    super.onReady();
  }

  loadAnimation() {
    controllerAnimation = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    animation = Tween<double>(begin: 0, end: 1).animate(controllerAnimation);

    ever(showList, (value) {
      if (value == true) {
        controllerAnimation.forward();
      }
    });

    Future.delayed(const Duration(milliseconds: 250), () {
      showList.value = true;
    });

    ever(selectedFilterSector, (value) async {
      await loadRankingCollaborators();
      resetAnimation();
    });

    ever(selectedFilterRanking, (value) {
      resetAnimation();
    });
  }

  void resetAnimation() {
    showList.value = false;
    controllerAnimation.reset();
    Future.delayed(const Duration(milliseconds: 250), () {
      showList.value = true;
    });
  }

  double computeTimeAnimation(int index, double delta, [double a = 0.5]) {
    if (index >= 20) {
      return 1;
    }

    if (delta <= 0) {
      return 0.0;
    }
    if (delta >= 1) {
      return 1.0;
    }
    double exponent = 1 + a * (index > 0 ? index : 0);
    return pow(delta, exponent).toDouble();
  }

  void loadAllData() async {
    await Future.wait([
      loadSectors(),
      loadRankingCollaborators(),
      loadRankingSectors(),
    ]);
  }

  Future<void> loadSectors() async {
    errorMessageLoadSectors.value = null;
    loadingSectorsList.value = true;

    try {
      Response res = await repoSectors.getSectors();

      await AuthStatusCode.getStatus(
        res,
        (message) {
          List<MenuItemData<String>> newListSectors = [];
          for (var sec in res.body) {
            newListSectors.add(MenuItemData(label: sec, value: sec));
          }
          listSetors = [
            MenuItemData(label: "Todos setores", value: "Todos setores"),
            ...newListSectors,
          ];
        },
        (error) {
          errorMessageLoadSectors.value = error;
        },
      );
    } catch (e) {
      errorMessageLoadSectors.value =
          "Ocorreu um erro inesperado ao tentar carregar a lista de setores";
    } finally {
      loadingSectorsList.value = false;
    }
  }

  /// `true` quando a resposta paginada (`PageResponse`) já é a última página.
  bool _isLastPage(dynamic body) {
    final number = (body is Map ? body['number'] : null) ?? 0;
    final totalPages = (body is Map ? body['totalPages'] : null) ?? 0;
    return (number + 1) >= totalPages;
  }

  Future<void> loadRankingCollaborators({int page = 0}) async {
    final bool isFirstPage = page == 0;

    if (isFirstPage) {
      if (loadingMoreIndividual.value) return;
    } else {
      if (_individualIsLast || loadingMoreIndividual.value) return;
      loadingMoreIndividual.value = true;
    }

    try {
      Response res;

      if (selectedFilterSector.value == "Todos setores") {
        res = await repo.getRanking(
          page: page,
          size: _pageSize,
          skipLoading: !isFirstPage,
        );
      } else {
        res = await repo.getRankingBySector(
          selectedFilterSector.value,
          page: page,
          size: _pageSize,
          skipLoading: !isFirstPage,
        );
      }

      await AuthStatusCode.getStatus(
        res,
        (message) {
          final novos = <PositionRankingIndividualModel>[];
          for (var elem in (res.body['content'] ?? [])) {
            novos.add(PositionRankingIndividualModel.fromMap(elem));
          }

          if (isFirstPage) {
            rankingIndividual.assignAll(novos);
          } else {
            final existentes =
                rankingIndividual.map((p) => p.position).toSet();
            rankingIndividual.addAll(
              novos.where((p) => !existentes.contains(p.position)),
            );
          }

          _individualPage = page;
          _individualIsLast = _isLastPage(res.body);
          errorMessageLoadColaborators.value = null;
        },
        (error) {
          // Falha ao paginar não descarta a lista já carregada; só a primeira
          // página troca a tela pela mensagem de erro.
          if (isFirstPage) errorMessageLoadColaborators.value = error;
        },
      );
    } catch (e, stacktrace) {
      print(e);
      print(stacktrace);
      if (isFirstPage) {
        errorMessageLoadColaborators.value =
            "Ocorreu um erro inesperado ao tentar carregar o ranking de colaboradores";
      }
    } finally {
      loadingMoreIndividual.value = false;
    }
  }

  /// Carrega a próxima página do ranking individual. Ignorado na última página
  /// ou quando já há uma requisição em andamento.
  Future<void> loadMoreRankingCollaborators() async {
    if (_individualIsLast || loadingMoreIndividual.value) return;
    await loadRankingCollaborators(page: _individualPage + 1);
  }

  Future<void> loadRankingSectors({int page = 0}) async {
    final bool isFirstPage = page == 0;

    if (isFirstPage) {
      if (loadingMoreSectors.value) return;
    } else {
      if (_sectorIsLast || loadingMoreSectors.value) return;
      loadingMoreSectors.value = true;
    }

    try {
      final res = await repo.getSectors(
        page: page,
        size: _pageSize,
        skipLoading: !isFirstPage,
      );

      await AuthStatusCode.getStatus(
        res,
        (message) {
          final novos = <PositionRankingSectorModel>[];
          for (var elem in (res.body['content'] ?? [])) {
            novos.add(PositionRankingSectorModel.fromMap(elem));
          }

          if (isFirstPage) {
            rankingSector.assignAll(novos);
          } else {
            final existentes = rankingSector.map((p) => p.position).toSet();
            rankingSector.addAll(
              novos.where((p) => !existentes.contains(p.position)),
            );
          }

          _sectorPage = page;
          _sectorIsLast = _isLastPage(res.body);
          errorMessageLoadRankingSectors.value = null;
        },
        (error) {
          if (isFirstPage) errorMessageLoadRankingSectors.value = error;
        },
      );
    } catch (e, stacktrace) {
      print(e);
      print(stacktrace);
      if (isFirstPage) {
        errorMessageLoadRankingSectors.value =
            "Ocorreu um erro inesperado ao tentar carregar o ranking de setores";
      }
    } finally {
      loadingMoreSectors.value = false;
    }
  }

  /// Carrega a próxima página do ranking setorial.
  Future<void> loadMoreRankingSectors() async {
    if (_sectorIsLast || loadingMoreSectors.value) return;
    await loadRankingSectors(page: _sectorPage + 1);
  }
}
