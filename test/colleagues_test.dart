import 'dart:typed_data';

import 'package:app_colabora_unimedjp/app/data/models/collaborator/colleague.model.dart';
import 'package:app_colabora_unimedjp/app/data/repository/collaborator/colleagues.repository.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/colleagues/controller/colleague_profile.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/colleagues/controller/colleagues_search.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/tier_badge.component.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, dynamic> _colleague(int i, {bool following = false}) => {
  'userId': 'user$i',
  'name': 'Colega $i',
  'sector': 'TI',
  'position': 'Analista',
  'photo': null,
  'following': following,
  'me': false,
};

/// Simula o backend: GET /colleagues paginado sobre [total] colegas,
/// filtrando por nome, e POST/DELETE follow.
class _FakeColleaguesRepository extends ColleaguesRepository {
  _FakeColleaguesRepository({this.total = 45});

  final int total;
  final List<String> calls = [];
  bool failFollow = false;
  int followers = 10;

  @override
  Future<Response> search({String? search, int page = 0, int size = 20}) async {
    calls.add('search:${search ?? ''}:$page');
    final all = [
      for (var i = 0; i < total; i++) _colleague(i),
    ].where((c) => search == null || search.isEmpty || '${c['name']}'.contains(search)).toList();
    final start = page * size;
    final end = (start + size).clamp(0, all.length);
    return Response(
      statusCode: 200,
      body: {
        'content': start >= all.length ? [] : all.sublist(start, end),
        'totalPages': (all.length / size).ceil(),
        'totalElements': all.length,
        'size': size,
        'number': page,
      },
    );
  }

  Response _followResponse(String userId, bool following) {
    if (failFollow) return const Response(statusCode: 500, body: {'message': 'erro'});
    followers += following ? 1 : -1;
    return Response(
      statusCode: 200,
      body: {'userId': userId, 'following': following, 'followersCount': followers},
    );
  }

  @override
  Future<Response> follow(String userId) async {
    calls.add('follow:$userId');
    return _followResponse(userId, true);
  }

  @override
  Future<Response> unfollow(String userId) async {
    calls.add('unfollow:$userId');
    return _followResponse(userId, false);
  }

  @override
  Future<Response> getProfile(String? userId) async => Response(
    statusCode: 200,
    body: {
      'userId': userId ?? 'eu',
      'name': 'Maria Souza',
      'sector': 'TI',
      'position': 'Analista',
      'bio': 'Oi!',
      'followersCount': followers,
      'followingCount': 2,
      'following': false,
      'me': userId == null,
      'ranking': {
        'position': 5,
        'balance': 2900,
        'level': 'PRATA',
        'nextLevel': 'OURO',
        'nextLevelPoints': 3296,
        'pointsToNextLevel': 396,
      },
    },
  );

  @override
  Future<Uint8List?> getPhoto(String userId) async => null;

  @override
  Future<Response> updateBio(String? bio) async {
    calls.add('bio:$bio');
    return Response(statusCode: 200, body: {'bio': bio});
  }
}

void main() {
  setUp(() => Get.testMode = true);

  group('Modelos de colegas', () {
    test('perfil lê ranking, contadores e bio', () {
      final profile = ColleagueProfileModel.fromJson({
        'userId': 'maria',
        'name': 'Maria',
        'bio': null,
        'followersCount': 3,
        'followingCount': 1,
        'following': true,
        'me': false,
        'ranking': {'position': 1, 'balance': 4000, 'level': 'OURO', 'pointsToNextLevel': 0},
      });

      expect(profile.followersCount, 3);
      expect(profile.following, isTrue);
      expect(profile.bio, isNull);
      expect(profile.ranking.position, 1);
      expect(profile.ranking.level, 'OURO');
      expect(profile.ranking.nextLevel, isNull);
      expect(profile.ranking.nextLevelPoints, isNull);
    });

    test('perfil sem ranking não quebra', () {
      final profile = ColleagueProfileModel.fromJson({'userId': 'x', 'name': 'X'});

      expect(profile.ranking.position, 0);
      expect(profile.ranking.balance, 0);
    });

    test('medalha a partir da chave do backend', () {
      expect(TierMedal.fromKey('OURO'), TierMedal.ouro);
      expect(TierMedal.fromKey('prata'), TierMedal.prata);
      expect(TierMedal.fromKey('BRONZE'), TierMedal.bronze);
      expect(TierMedal.fromKey(null), TierMedal.iniciante);
    });
  });

  group('Busca de colegas', () {
    test('carrega a primeira página e as seguintes sob demanda', () async {
      final repo = _FakeColleaguesRepository(total: 45);
      final controller = ColleaguesSearchController(repository: repo)..onInit();

      await controller.loadFirstPage();
      expect(controller.items.length, 20);
      expect(controller.isLast, isFalse);

      await controller.loadMore();
      await controller.loadMore();
      expect(controller.items.length, 45);
      expect(controller.isLast, isTrue);

      await controller.loadMore();
      expect(repo.calls.where((c) => c.startsWith('search')).length, 3);
      controller.onClose();
    });

    test('buscar por nome recomeça da página 0', () async {
      final repo = _FakeColleaguesRepository(total: 45);
      final controller = ColleaguesSearchController(repository: repo)..onInit();
      await controller.loadFirstPage();

      await controller.applySearch('  Colega 4 ');

      expect(controller.search.value, 'Colega 4');
      expect(repo.calls.last, 'search:Colega 4:0');
      // "Colega 4", "Colega 40".."Colega 44"
      expect(controller.items.length, 6);
      controller.onClose();
    });

    test('seguir é otimista e desfaz quando a API falha', () async {
      final repo = _FakeColleaguesRepository(total: 3);
      final controller = ColleaguesSearchController(repository: repo)..onInit();
      await controller.loadFirstPage();
      final first = controller.items.first;

      expect(await controller.toggleFollow(first), isTrue);
      expect(controller.items.first.following, isTrue);
      expect(repo.calls.last, 'follow:user0');

      repo.failFollow = true;
      expect(await controller.toggleFollow(controller.items.first), isFalse);
      expect(controller.items.first.following, isTrue, reason: 'voltou ao estado anterior');
      expect(controller.pendingFollow, isEmpty);
      controller.onClose();
    });
  });

  group('Perfil do colega', () {
    test('seguir atualiza botão e contador, e a busca aberta recebe a mudança', () async {
      final repo = _FakeColleaguesRepository(total: 3);
      final search = ColleaguesSearchController(repository: repo)..onInit();
      await search.loadFirstPage();

      final profile = ColleagueProfileController(userId: 'user1', repository: repo)..onInit();
      await profile.load();
      expect(profile.profile.value!.followersCount, 10);

      expect(await profile.toggleFollow(), isTrue);
      expect(profile.profile.value!.following, isTrue);
      expect(profile.profile.value!.followersCount, 11);

      await Future<void>.delayed(Duration.zero);
      expect(search.items.firstWhere((c) => c.userId == 'user1').following, isTrue);

      profile.onClose();
      search.onClose();
    });

    test('falha ao seguir restaura contador', () async {
      final repo = _FakeColleaguesRepository()..failFollow = true;
      final profile = ColleagueProfileController(userId: 'user1', repository: repo)..onInit();
      await profile.load();

      expect(await profile.toggleFollow(), isFalse);
      expect(profile.profile.value!.following, isFalse);
      expect(profile.profile.value!.followersCount, 10);
      profile.onClose();
    });

    test('só o próprio perfil salva a bio; vazio apaga', () async {
      final repo = _FakeColleaguesRepository();
      final other = ColleagueProfileController(userId: 'user1', repository: repo)..onInit();
      await other.load();
      expect(await other.saveBio('oi'), isNotNull);

      final me = ColleagueProfileController(repository: repo)..onInit();
      await me.load();
      expect(await me.saveBio('  Sou da TI  '), isNull);
      expect(me.profile.value!.bio, 'Sou da TI');
      expect(await me.saveBio('   '), isNull);
      expect(me.profile.value!.bio, isNull);
      expect(repo.calls.where((c) => c.startsWith('bio')), ['bio:Sou da TI', 'bio:null']);

      other.onClose();
      me.onClose();
    });
  });
}
