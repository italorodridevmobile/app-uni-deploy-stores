import 'dart:typed_data';

import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../provider/api.provider.dart';

/// Rede de colegas: busca, perfil público, seguir e bio.
class ColleaguesRepository {
  final ApiProvider api = ApiProvider();

  Future<Response> search({
    String? search,
    int page = 0,
    int size = 20,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/colleagues',
        query: {
          'page': '$page',
          'size': '$size',
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
        },
        skipLoading: true,
      ),
      logDebug: 'searchColleagues',
    );
  }

  /// [userId] null carrega o perfil do próprio colaborador.
  Future<Response> getProfile(String? userId) async {
    final router = userId == null
        ? '/colleagues/me'
        : '/colleagues/${Uri.encodeComponent(userId)}';
    return await AsyncExtension.retry(
      () => api.sendGet(router: router, skipLoading: true),
      logDebug: 'getColleagueProfile',
    );
  }

  Future<Uint8List?> getPhoto(String userId) async {
    return await api.sendGetBytes(
      router: '/profile/${Uri.encodeComponent(userId)}/photo',
    );
  }

  Future<Response> follow(String userId) async {
    return await api.sendPost(
      router: '/colleagues/${Uri.encodeComponent(userId)}/follow',
      skipLoading: true,
    );
  }

  Future<Response> unfollow(String userId) async {
    return await api.sendDelete(
      router: '/colleagues/${Uri.encodeComponent(userId)}/follow',
      skipLoading: true,
    );
  }

  /// [followers] true lista quem segue [userId]; false, quem [userId] segue.
  Future<Response> getFollows(
    String userId, {
    required bool followers,
    int page = 0,
    int size = 20,
  }) async {
    final kind = followers ? 'followers' : 'following';
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/colleagues/${Uri.encodeComponent(userId)}/$kind',
        query: {'page': '$page', 'size': '$size'},
        skipLoading: true,
      ),
      logDebug: 'getColleagueFollows',
    );
  }

  Future<Response> updateBio(String? bio) async {
    return await api.sendPut(
      router: '/colleagues/me/bio',
      body: {'bio': bio},
    );
  }
}
