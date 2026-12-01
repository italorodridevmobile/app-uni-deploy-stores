import 'dart:async';

import 'package:get/get.dart';

import '../../../../data/models/collaborator/colleague.model.dart';
import '../../../../data/repository/collaborator/colleagues.repository.dart';

/// Avisa todas as telas abertas quando o colaborador segue/deixa de seguir
/// alguém, para a busca e as listas refletirem o que mudou no perfil.
class ColleagueFollowBus {
  ColleagueFollowBus._();

  static final StreamController<FollowResultModel> _controller =
      StreamController<FollowResultModel>.broadcast();

  static Stream<FollowResultModel> get stream => _controller.stream;

  static void emit(FollowResultModel result) => _controller.add(result);
}

/// Segue/deixa de seguir chamando a API. Devolve o resultado do servidor ou
/// null se falhou (o chamador desfaz a atualização otimista).
Future<FollowResultModel?> requestFollow(
  ColleaguesRepository repo,
  String userId, {
  required bool follow,
}) async {
  try {
    final res = follow ? await repo.follow(userId) : await repo.unfollow(userId);
    if (res.statusCode == 200 && res.body is Map) {
      final result = FollowResultModel.fromJson(
        Map<String, dynamic>.from(res.body),
      );
      ColleagueFollowBus.emit(result);
      return result;
    }
  } catch (_) {}
  return null;
}

/// Lista paginada de colegas (busca, seguidores, seguindo) com scroll
/// infinito e botão seguir otimista.
abstract class ColleagueListController extends GetxController {
  ColleagueListController({ColleaguesRepository? repository})
    : repo = repository ?? ColleaguesRepository();

  static const int pageSize = 20;

  final ColleaguesRepository repo;

  final RxList<ColleagueSummaryModel> items = <ColleagueSummaryModel>[].obs;
  final RxBool loadingFirst = false.obs;
  final RxBool loadingMore = false.obs;
  final Rx<String?> error = Rx(null);

  /// userIds com requisição de seguir em andamento (evita toque duplo).
  final RxSet<String> pendingFollow = <String>{}.obs;

  int _page = 0;
  bool _isLast = false;
  int _requestId = 0;
  StreamSubscription<FollowResultModel>? _busSubscription;

  bool get isLast => _isLast;

  Future<Response> fetchPage(int page);

  @override
  void onInit() {
    super.onInit();
    _busSubscription = ColleagueFollowBus.stream.listen(_applyFollow);
  }

  @override
  void onClose() {
    _busSubscription?.cancel();
    super.onClose();
  }

  Future<void> loadFirstPage() => _load(0);

  Future<void> loadMore() async {
    if (_isLast || loadingMore.value || loadingFirst.value) return;
    await _load(_page + 1);
  }

  Future<void> _load(int page) async {
    final isFirst = page == 0;
    final requestId = isFirst ? ++_requestId : _requestId;

    if (isFirst) {
      loadingFirst.value = true;
      error.value = null;
    } else {
      loadingMore.value = true;
    }

    try {
      final res = await fetchPage(page);
      // Uma busca nova começou enquanto esta respondia: descarta.
      if (requestId != _requestId) return;

      if (res.statusCode == 200 && res.body is Map) {
        final body = Map<String, dynamic>.from(res.body);
        final novos = ((body['content'] ?? []) as List)
            .map((e) => ColleagueSummaryModel.fromJson(
                  Map<String, dynamic>.from(e),
                ))
            .toList();

        if (isFirst) {
          items.assignAll(novos);
        } else {
          final existentes = items.map((c) => c.userId).toSet();
          items.addAll(novos.where((c) => !existentes.contains(c.userId)));
        }
        _page = page;
        final number = body['number'] ?? page;
        final totalPages = body['totalPages'] ?? 0;
        _isLast = (number + 1) >= totalPages;
      } else if (isFirst) {
        error.value = 'Não foi possível carregar os colegas.';
      }
    } catch (_) {
      if (isFirst && requestId == _requestId) {
        error.value = 'Não foi possível carregar os colegas.';
      }
    } finally {
      if (requestId == _requestId) {
        if (isFirst) loadingFirst.value = false;
        loadingMore.value = false;
      }
    }
  }

  /// Atualiza na hora e desfaz se a API falhar. Devolve false em caso de erro.
  Future<bool> toggleFollow(ColleagueSummaryModel colleague) async {
    if (colleague.me || pendingFollow.contains(colleague.userId)) return true;

    final target = !colleague.following;
    pendingFollow.add(colleague.userId);
    _setFollowing(colleague.userId, target);

    final result = await requestFollow(repo, colleague.userId, follow: target);
    pendingFollow.remove(colleague.userId);

    if (result == null) {
      _setFollowing(colleague.userId, !target);
      return false;
    }
    return true;
  }

  void _applyFollow(FollowResultModel result) {
    _setFollowing(result.userId, result.following);
  }

  void _setFollowing(String userId, bool following) {
    final index = items.indexWhere((c) => c.userId == userId);
    if (index < 0 || items[index].following == following) return;
    items[index].following = following;
    items.refresh();
  }
}
