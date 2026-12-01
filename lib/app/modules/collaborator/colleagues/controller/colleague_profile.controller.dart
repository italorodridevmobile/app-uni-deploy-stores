import 'dart:async';
import 'dart:typed_data';

import 'package:get/get.dart';

import '../../../../data/models/collaborator/colleague.model.dart';
import '../../../../data/repository/collaborator/colleagues.repository.dart';
import 'colleague_list.controller.dart';

/// Perfil de um colega. [userId] null abre o perfil do próprio colaborador.
class ColleagueProfileController extends GetxController {
  ColleagueProfileController({this.userId, ColleaguesRepository? repository})
    : repo = repository ?? ColleaguesRepository();

  final String? userId;
  final ColleaguesRepository repo;

  final Rx<ColleagueProfileModel?> profile = Rx(null);
  final Rx<Uint8List?> photo = Rx(null);
  final RxBool loading = false.obs;
  final RxBool error = false.obs;
  final RxBool followPending = false.obs;
  final RxBool savingBio = false.obs;

  StreamSubscription<FollowResultModel>? _busSubscription;

  @override
  void onInit() {
    super.onInit();
    // Mudança feita em outra tela (ex.: lista de seguidores aberta por cima).
    _busSubscription = ColleagueFollowBus.stream.listen((result) {
      final current = profile.value;
      if (current == null || current.userId != result.userId) return;
      current.following = result.following;
      current.followersCount = result.followersCount;
      profile.refresh();
    });
  }

  @override
  void onReady() {
    super.onReady();
    load();
  }

  @override
  void onClose() {
    _busSubscription?.cancel();
    super.onClose();
  }

  Future<void> load() async {
    loading.value = true;
    error.value = false;
    try {
      final res = await repo.getProfile(userId);
      if (res.statusCode == 200 && res.body is Map) {
        final data = ColleagueProfileModel.fromJson(
          Map<String, dynamic>.from(res.body),
        );
        profile.value = data;
        _loadPhoto(data.userId);
      } else {
        error.value = true;
      }
    } catch (_) {
      error.value = true;
    } finally {
      loading.value = false;
    }
  }

  Future<void> _loadPhoto(String id) async {
    try {
      photo.value = await repo.getPhoto(id);
    } catch (_) {
      photo.value = null;
    }
  }

  /// Atualização otimista: muda o botão e o contador na hora e desfaz se a
  /// API falhar. Devolve false em caso de erro.
  Future<bool> toggleFollow() async {
    final current = profile.value;
    if (current == null || current.me || followPending.value) return true;

    final target = !current.following;
    final previousCount = current.followersCount;
    followPending.value = true;
    current.following = target;
    current.followersCount = previousCount + (target ? 1 : -1);
    profile.refresh();

    final result = await requestFollow(repo, current.userId, follow: target);
    followPending.value = false;

    if (result == null) {
      current.following = !target;
      current.followersCount = previousCount;
      profile.refresh();
      return false;
    }
    current.following = result.following;
    current.followersCount = result.followersCount;
    profile.refresh();
    return true;
  }

  /// Salva a bio. Devolve a mensagem de erro, ou null se deu certo.
  Future<String?> saveBio(String text) async {
    final current = profile.value;
    if (current == null || !current.me) return 'Perfil indisponível';

    savingBio.value = true;
    try {
      final value = text.trim().isEmpty ? null : text.trim();
      final res = await repo.updateBio(value);
      if (res.statusCode == 200) {
        final body = res.body is Map ? Map<String, dynamic>.from(res.body) : {};
        current.bio = body['bio'];
        profile.refresh();
        return null;
      }
      final message = res.body is Map ? res.body['message'] : null;
      return message?.toString() ?? 'Não foi possível salvar a bio.';
    } catch (_) {
      return 'Não foi possível salvar a bio.';
    } finally {
      savingBio.value = false;
    }
  }
}
