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

  Future<void> loadRankingCollaborators() async {
    try {
      Response res;

      if (selectedFilterSector.value == "Todos setores") {
        res = await repo.getRanking();
      } else {
        res = await repo.getRankingBySector(selectedFilterSector.value);
      }

      await AuthStatusCode.getStatus(
        res,
        (message) {
          List<PositionRankingIndividualModel> newRankingIndividual = [];

          for (var elem in res.body['content']) {
            newRankingIndividual.add(
              PositionRankingIndividualModel.fromMap(elem),
            );
          }

          rankingIndividual.assignAll(newRankingIndividual);

          errorMessageLoadColaborators.value = null;
        },
        (error) {
          errorMessageLoadColaborators.value = error;
        },
      );
    } catch (e, stacktrace) {
      print(e);
      print(stacktrace);
      errorMessageLoadColaborators.value =
          "Ocorreu um erro inesperado ao tentar carregar o ranking de colaboradores";
    }
  }

  Future<void> loadRankingSectors() async {
    try {
      final res = await repo.getSectors();

      await AuthStatusCode.getStatus(
        res,
        (message) {
          List<PositionRankingSectorModel> newRankingSector = [];

          for (var elem in res.body['content']) {
            newRankingSector.add(PositionRankingSectorModel.fromMap(elem));
          }

          rankingSector.assignAll(newRankingSector);

          errorMessageLoadRankingSectors.value = null;
        },
        (error) {
          errorMessageLoadRankingSectors.value = error;
        },
      );
    } catch (e, stacktrace) {
      print(e);
      print(stacktrace);
      errorMessageLoadRankingSectors.value =
          "Ocorreu um erro inesperado ao tentar carregar o ranking de setores";
    }
  }
}
