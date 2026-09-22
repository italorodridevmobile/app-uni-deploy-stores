import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../../data/models/collaborator/notification.model.dart';
import '../../../../data/repository/collaborator/notifications.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../../services/authentication.service.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';

/// Abas: 0 = "Minhas" (endereçadas ao colaborador), 1 = "Geral" (broadcast).
/// O backend já filtra por aba, mês e página; aqui só acumulamos as páginas.
class NotificationsController extends GetxController {
  static const int _pageSize = 20;
  static const int _tabMine = 0;
  static const int _tabGeneral = 1;

  NotificationsRepository repo = NotificationsRepository();

  /// Lista exibida (da aba selecionada).
  ValueNotifier<List<NotificationModel>> listNotificationsFilter =
      ValueNotifier([]);
  ValueNotifier<DateTime> selectedMonth = ValueNotifier(_currentMonth());
  ValueNotifier<bool> isLoadingMore = ValueNotifier(false);

  int _tabIndex = _tabMine;
  int _generation = 0; // invalida respostas de um mês anterior
  final List<List<NotificationModel>> _items = [[], []];
  final List<int> _currentPage = [0, 0];
  final List<bool> _isLast = [false, false];
  final List<bool> _loaded = [false, false];
  final List<bool> _loading = [false, false];

  static DateTime _currentMonth() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  @override
  void onReady() {
    _loadPage(_tabIndex, 0);
    super.onReady();
  }

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  bool get canGoToNextMonth => selectedMonth.value.isBefore(_currentMonth());

  String get _monthKey {
    final m = selectedMonth.value;
    return '${m.year}-${m.month.toString().padLeft(2, '0')}';
  }

  void onChangeTab(int index) {
    _tabIndex = index;
    _publish();
    if (!_loaded[index]) _loadPage(index, 0);
  }

  void previousMonth() {
    final m = selectedMonth.value;
    _changeMonth(DateTime(m.year, m.month - 1));
  }

  void nextMonth() {
    if (!canGoToNextMonth) return;
    final m = selectedMonth.value;
    _changeMonth(DateTime(m.year, m.month + 1));
  }

  Future<void> loadMore() async {
    if (_isLast[_tabIndex] || _loading[_tabIndex]) return;
    await _loadPage(_tabIndex, _currentPage[_tabIndex] + 1);
  }

  void _changeMonth(DateTime month) {
    selectedMonth.value = month;
    _generation++;
    for (var i = 0; i < _items.length; i++) {
      _items[i] = [];
      _currentPage[i] = 0;
      _isLast[i] = false;
      _loaded[i] = false;
      _loading[i] = false;
    }
    isLoadingMore.value = false;
    _publish();
    _loadPage(_tabIndex, 0);
  }

  void _publish() {
    listNotificationsFilter.value = List.of(_items[_tabIndex]);
  }

  Future<void> _loadPage(int tab, int page) async {
    if (_loading[tab]) return;

    // Sem userId a aba "Minhas" cairia no broadcast do backend.
    if (tab == _tabMine && (getUser().userSession.value?.userId ?? '').isEmpty) {
      _loaded[tab] = true;
      _isLast[tab] = true;
      return;
    }

    final generation = _generation;
    _loading[tab] = true;
    if (page > 0) isLoadingMore.value = true;

    try {
      Response res = await repo.getNotifications(
        general: tab == _tabGeneral,
        month: _monthKey,
        page: page,
        size: _pageSize,
      );

      if (generation != _generation) return;

      await AuthStatusCode.getStatus(
        res,
        (success) {
          if (res.body == null) return;

          final List<NotificationModel> list = [
            for (var i in res.body['content'] ?? [])
              NotificationModel.fromJson(i),
          ];

          _items[tab] = page == 0 ? list : [..._items[tab], ...list];
          _currentPage[tab] = page;
          _isLast[tab] = page + 1 >= (res.body['totalPages'] ?? 0);
          _loaded[tab] = true;

          if (tab == _tabIndex) _publish();
        },
        (error) async {
          await SnackbarAppComponent.show(Get.context!, text: error);
        },
      );
    } finally {
      if (generation == _generation) {
        _loading[tab] = false;
        isLoadingMore.value = false;
      }
    }
  }
}
