import 'dart:io';

import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:app_colabora_unimedjp/app/services/authentication.service.dart';
import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:app_colabora_unimedjp/app/services/profile.service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Servidor local que responde, em ordem, os status de [script] (o último se
/// repete) e registra cada requisição recebida.
class _FakeBackend {
  _FakeBackend(this.script);

  final List<int> script;
  final requests = <HttpRequest>[];
  final idempotencyKeys = <String?>[];
  late HttpServer _server;

  String get url => 'http://127.0.0.1:${_server.port}';

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen((req) async {
      final i = requests.length;
      requests.add(req);
      idempotencyKeys.add(req.headers.value('Idempotency-Key'));
      await req.drain<void>();
      req.response
        ..statusCode = script[i < script.length ? i : script.length - 1]
        ..headers.contentType = ContentType.json
        ..write('{"ok":true}');
      await req.response.close();
    });
  }

  Future<void> stop() => _server.close(force: true);
}

void main() {
  late _FakeBackend backend;
  late ApiProvider api;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // O binding de teste troca o HttpClient por um falso que sempre devolve
    // 400; aqui queremos rede de verdade contra o servidor local.
    HttpOverrides.global = null;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    Get.testMode = true;
    Get.put(ConfigService());
    final auth = Get.put(AuthenticationService());
    await auth.init();
    Get.put(ProfileService());
  });

  tearDown(() async {
    await backend.stop();
    Get.reset();
  });

  Future<Response> post(List<int> script) async {
    backend = _FakeBackend(script);
    await backend.start();
    api = ApiProvider(
      baseUrlOverride: backend.url,
      retryBaseDelay: const Duration(milliseconds: 1),
    );
    return api.sendPost(router: '/x', body: {}, skipAuthorization: true);
  }

  Future<Response> get(List<int> script) async {
    backend = _FakeBackend(script);
    await backend.start();
    api = ApiProvider(
      baseUrlOverride: backend.url,
      retryBaseDelay: const Duration(milliseconds: 1),
    );
    return api.sendGet(router: '/x', skipAuthorization: true);
  }

  group('GET (idempotente)', () {
    test('repete falhas temporárias até dar certo', () async {
      final res = await get([503, 502, 200]);
      expect(res.statusCode, 200);
      expect(backend.requests, hasLength(3));
    });

    test('não envia Idempotency-Key', () async {
      await get([200]);
      expect(backend.idempotencyKeys.single, isNull);
    });
  });

  group('POST (escrita)', () {
    test('sucesso: uma única chamada', () async {
      final res = await post([201]);
      expect(res.statusCode, 201);
      expect(backend.requests, hasLength(1));
    });

    test('503 = servidor recusou sem executar: repete', () async {
      final res = await post([503, 200]);
      expect(res.statusCode, 200);
      expect(backend.requests, hasLength(2));
    });

    test('429 = rate limit: repete', () async {
      final res = await post([429, 200]);
      expect(res.statusCode, 200);
      expect(backend.requests, hasLength(2));
    });

    test('403 = barrado no filtro de segurança: repete e depois sai', () async {
      final res = await post([403]);
      expect(backend.requests, hasLength(3));
      expect(res.statusCode, 1502);
    });

    test('504 = pode ter executado: NÃO repete (evita duplicar)', () async {
      final res = await post([504, 200]);
      expect(res.statusCode, 504);
      expect(backend.requests, hasLength(1));
    });

    test('502 = pode ter executado: NÃO repete', () async {
      final res = await post([502, 200]);
      expect(res.statusCode, 502);
      expect(backend.requests, hasLength(1));
    });

    test('500 e 4xx de negócio não são repetidos', () async {
      expect((await post([500])).statusCode, 500);
      expect(backend.requests, hasLength(1));
      await backend.stop();
      expect((await post([400])).statusCode, 400);
      expect(backend.requests, hasLength(1));
    });

    test('401 chega como 401 (login trata "senha incorreta")', () async {
      final res = await post([401]);
      expect(res.statusCode, 401);
      expect(backend.requests, hasLength(1));
    });

    test('mesma Idempotency-Key em todas as tentativas', () async {
      await post([503, 503, 200]);
      expect(backend.idempotencyKeys, hasLength(3));
      expect(backend.idempotencyKeys.first, isNotNull);
      expect(backend.idempotencyKeys.first, hasLength(32));
      expect(backend.idempotencyKeys.toSet(), hasLength(1));
    });

    test('operações diferentes têm chaves diferentes', () async {
      await post([200]);
      final first = backend.idempotencyKeys.single;
      await backend.stop();
      await post([200]);
      expect(backend.idempotencyKeys.single, isNot(first));
    });

    test(
      'conexão recusada (nada foi enviado): repete e devolve 1500',
      () async {
        backend = _FakeBackend([200]);
        await backend.start();
        final port = backend._server.port;
        await backend.stop(); // porta fica fechada → connection refused
        api = ApiProvider(
          baseUrlOverride: 'http://127.0.0.1:$port',
          retryBaseDelay: const Duration(milliseconds: 1),
        );
        final sw = Stopwatch()..start();
        final res = await api.sendPost(
          router: '/x',
          body: {},
          skipAuthorization: true,
        );
        expect(res.statusCode, 1500);
        expect(sw.elapsed, lessThan(const Duration(seconds: 10)));
      },
    );
  });
}
