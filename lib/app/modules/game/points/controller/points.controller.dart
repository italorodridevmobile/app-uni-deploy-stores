import 'package:app_colabora_unimedjp/app/data/models/game/historic_balance.model.dart';
import 'package:app_colabora_unimedjp/app/data/repository/game/points.repository.dart';
import 'package:app_colabora_unimedjp/app/data/utils/statuscode_validator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/models/collaborator/pagination.model.dart';
import '../../../../data/models/game/historic_points.model.dart';

class PointsController extends GetxController {
  PointsRepository repo = PointsRepository();
  ValueNotifier<List<HistoricPurchaseModel>> listHistoricPurchase =
      ValueNotifier([]);
  ValueNotifier<List<HistoricPointsModel>> listHistoricPoints = ValueNotifier(
    [],
  );
  ValueNotifier<bool> isLoadingEvent = ValueNotifier(false);
  ValueNotifier<bool> isLoadingMorePointsEvent = ValueNotifier(false);
  ValueNotifier<PaginationModel?> paginationHistoricPoints =
      ValueNotifier<PaginationModel>(PaginationModel());

  static const int _pointsPageSize = 5;
  int _currentPointsPage = 0;
  bool _isLastPoints = false;

  @override
  void onReady() {
    getAllPurchase();
    getHistoricPoints(page: 0, size: _pointsPageSize);
    super.onReady();
  }

  Future<void> getAllPurchase() async {
    final res = await repo.getPurchaseByUserId();

    await AuthStatusCode.getStatus(
      res,
      (message) async {
        if (res.body != null) {
          final list = (res.body as List)
              .map((i) => HistoricPurchaseModel.fromMap(i))
              .toList();
          listHistoricPurchase.value = list;
        }
      },
      (error) async {
        throw Exception(error);
      },
    );
  }

  Future<void> getHistoricPoints({required int page, required int size}) async {
    final bool isFirstPage = page == 0;

    if (isLoadingMorePointsEvent.value) return;
    if (!isFirstPage) isLoadingMorePointsEvent.value = true;

    try {
      final res = await repo.getHistoricPointsByUser(
        page: page,
        size: size,
        skipLoading: !isFirstPage,
      );

      await AuthStatusCode.getStatus(
        res,
        (message) async {
          if (res.body['content'] != null) {
            paginationHistoricPoints.value = PaginationModel.fromJson(res.body);
            // O PageResponse do backend não envia `last`; deriva de
            // `number`/`totalPages`.
            final number = res.body['number'] ?? page;
            final totalPages = res.body['totalPages'] ?? 0;
            _isLastPoints = (number + 1) >= totalPages;
            _currentPointsPage = page;

            final novos = (res.body['content'] as List)
                .map((i) => HistoricPointsModel.fromJson(i))
                .toList();

            if (isFirstPage) {
              listHistoricPoints.value = novos;
            } else {
              listHistoricPoints.value = [
                ...listHistoricPoints.value,
                ...novos,
              ];
            }
          }
        },
        (error) async {
          throw Exception(error);
        },
      );
    } finally {
      isLoadingMorePointsEvent.value = false;
    }
  }

  /// Carrega a próxima página do histórico de pontos. Ignorado quando já está
  /// na última página ou quando há uma requisição em andamento.
  Future<void> loadMoreHistoricPoints() async {
    if (_isLastPoints || isLoadingMorePointsEvent.value) return;
    await getHistoricPoints(
      page: _currentPointsPage + 1,
      size: _pointsPageSize,
    );
  }

  setLoading(isLoading) {
    isLoadingEvent.value = isLoading;
  }
}
