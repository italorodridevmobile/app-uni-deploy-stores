import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
// ignore: implementation_imports
import 'package:get/get_connect/http/src/exceptions/exceptions.dart'
    show GetHttpException;

import '../../routers/app_routers.dart';
import '../../services/authentication.service.dart';
import '../../services/config.service.dart';
import '../environments/environment.prod.dart';
import '../utils/token_validator.dart';

const baseUrl = EnvironmentProd.URL_DNS;

const int _maxAttempts = 3;

const bool _backendDedupesWrites = false;

enum _Failure { notProcessed, ambiguous }

final Random _random = Random.secure();

String _newIdempotencyKey() {
  final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

_Failure? _classifyResponse(Response res) {
  final status = res.statusCode;
  if (status == null) return _Failure.ambiguous;
  if (status == 403 || status == 429 || status == 503) {
    return _Failure.notProcessed;
  }
  if (status == 502 || status == 504) return _Failure.ambiguous;
  return null;
}

const _preSendErrnos = {111, 101, 113, 61, 51, 65, 10061, 10051, 10065, 1225};

final _errnoPattern = RegExp(r'errno = (\d+)');

bool _failedBeforeSending(String error) {
  if (error.contains('Failed host lookup')) return true;
  final errno = int.tryParse(_errnoPattern.firstMatch(error)?.group(1) ?? '');
  return errno != null && _preSendErrnos.contains(errno);
}

const _unauthorizedText = 'Operation Unauthorized';

const _unauthorizedResponse = Response(
  statusCode: 401,
  body: {"message": "Não autorizado."},
  statusText: "Unauthorized",
);

Duration _backoff(int attempt, int? baseMs) {
  final base = baseMs ?? 500;
  return Duration(
    milliseconds: base * (1 << (attempt - 1)) + _random.nextInt(300),
  );
}

const _timeoutResponse = Response(
  statusCode: 1501,
  body: {"message": "Tempo de resposta excedido, verifique sua conexão."},
  statusText: "Timeout",
);

const _connectionResponse = Response(
  statusCode: 1500,
  body: {"message": "Falha de conexão. Verifique sua internet (3G/4G/Wi-Fi)."},
  statusText: "Erro de conexão",
);

class ApiProvider extends GetConnect {
  ApiProvider({
    @visibleForTesting String? baseUrlOverride,
    @visibleForTesting Duration? retryBaseDelay,
  }) : _base = baseUrlOverride ?? baseUrl,
       _retryBaseMs = retryBaseDelay?.inMilliseconds,
       super(timeout: _requestTimeout);

  static const _requestTimeout = Duration(seconds: 40);

  final String _base;
  final int? _retryBaseMs;

  Future<Response> _handleRequest(
    Future<Response> Function(Map<String, String> headers) request,
    bool skipAuthorization,
    bool skipLoading,
    int? millisecondsRequest, {
    bool idempotent = false,
  }) async {
    final ConfigService configService = Get.find<ConfigService>();

    try {
      if (!skipLoading) {
        configService.increasseLoadingQueue();
      }

      final headers = {
        ...TokenValidator.getHeaders(skipAuthorization: skipAuthorization),
        if (!idempotent) 'Idempotency-Key': _newIdempotencyKey(),
      };

      Response? last;

      for (int attempt = 1; attempt <= _maxAttempts; attempt++) {
        _Failure? failure;

        String? transportError;
        try {
          final res = await request(headers).timeout(
            _requestTimeout + const Duration(seconds: 5),
          );
          if (res.statusCode == null) {
            transportError = res.statusText ?? '';
          } else {
            last = res;
            failure = _classifyResponse(res);
            if (failure == null) return res;
          }
        } on TimeoutException catch (e) {
          transportError = 'TimeoutException $e';
        } on GetHttpException catch (e) {
          if (e.toString().contains(_unauthorizedText)) {
            return _unauthorizedResponse;
          }
          transportError = e.toString();
        } on SocketException catch (e) {
          transportError = e.toString();
        }

        if (transportError != null) {
          if (transportError.contains('TimeoutException')) {
            last = _timeoutResponse;
            failure = _Failure.ambiguous;
          } else {
            last = _connectionResponse;
            failure = _failedBeforeSending(transportError)
                ? _Failure.notProcessed
                : _Failure.ambiguous;
          }
        }

        final canRetry =
            idempotent ||
            failure == _Failure.notProcessed ||
            (_backendDedupesWrites && failure == _Failure.ambiguous);

        if (attempt == _maxAttempts || !canRetry) break;

        if (kDebugMode) {
          debugPrint('[ApiProvider] tentativa $attempt falhou ($failure), repetindo');
        }
        await Future.delayed(
          _backoff(attempt, _retryBaseMs ?? millisecondsRequest),
        );
      }

      if (last?.statusCode == 403) {
        final AuthenticationService authenticationService =
            Get.find<AuthenticationService>();
        authenticationService.clearSession();
        Get.offAllNamed(RoutesApp.LOGIN);

        return const Response(
          statusCode: 1502,
          body: {
            "message":
                "Acesso negado após várias tentativas. Faça login novamente.",
          },
          statusText: "Sessão expirada ou inválida",
        );
      }

      if (last == null || last.statusCode == null) {
        return const Response(
          statusCode: 1503,
          body: {"message": "Sem resposta do servidor. Tente novamente."},
        );
      }

      return last;
    } on InvalidTokenException {
      final AuthenticationService authenticationService =
          Get.find<AuthenticationService>();
      authenticationService.clearSession();
      Get.offAllNamed(RoutesApp.LOGIN);
      return const Response(
        statusCode: 1502,
        body: {
          "message": "Sua sessão expirou, por favor realize o login novamente.",
        },
        statusText: "Sessão expirada",
      );
    } catch (e) {
      if (kDebugMode) debugPrint('[ApiProvider] erro inesperado: $e');
      return const Response(
        statusCode: 1503,
        body: {"message": "Erro inesperado. Tente novamente."},
        statusText: "Erro desconhecido",
      );
    } finally {
      if (!skipLoading) {
        configService.decreasseLoadingQueue();
      }
    }
  }

  Future<Response> sendGet({
    required String router,
    Map<String, dynamic>? query,
    bool skipAuthorization = false,
    bool skipLoading = false,
    int? millisecondsRequest,
  }) async {
    return _handleRequest(
      (headers) => get(_base + router, headers: headers, query: query),
      skipAuthorization,
      skipLoading,
      millisecondsRequest,
      idempotent: true,
    );
  }

  Future<Uint8List?> sendGetBytes({
    required String router,
    bool skipAuthorization = false,
  }) async {
    try {
      final headers = TokenValidator.getHeaders(
        skipAuthorization: skipAuthorization,
      );

      final response = await dio.Dio().get<List<int>>(
        _base + router,
        options: dio.Options(
          headers: headers,
          responseType: dio.ResponseType.bytes,
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode != 200 || response.data == null) {
        return null;
      }

      return Uint8List.fromList(response.data!);
    } catch (_) {
      return null;
    }
  }

  Future<Response> sendPost({
    required String router,
    dynamic body,
    bool skipAuthorization = false,
    bool skipLoading = false,
    int? millisecondsRequest,
    Map<String, String>? extraHeaders,
  }) async {
    return _handleRequest(
      (headers) => post(
        _base + router,
        body,
        headers: {...headers, ...?extraHeaders},
      ),
      skipAuthorization,
      skipLoading,
      millisecondsRequest,
    );
  }

  Future<Response> sendPostMultipart({
    required String router,
    required FormData body,
    bool skipLoading = false,
  }) async {
    return _handleRequest(
      (headers) => post(
        _base + router,
        body,
        headers: _withoutContentType(headers),
      ),
      false,
      skipLoading,
      null,
    );
  }

  Future<Response> sendPutMultipart({
    required String router,
    required FormData body,
    bool skipLoading = false,
  }) async {
    return _handleRequest(
      (headers) => put(
        _base + router,
        body,
        headers: _withoutContentType(headers),
      ),
      false,
      skipLoading,
      null,
    );
  }

  Map<String, String> _withoutContentType(Map<String, String> headers) {
    return Map.of(headers)
      ..removeWhere((key, _) => key.toLowerCase() == 'content-type');
  }

  Future<Response> sendPatch({
    required String router,
    dynamic body,
    bool skipAuthorization = false,
    bool skipLoading = false,
    int? millisecondsRequest,
  }) async {
    return _handleRequest(
      (headers) => patch(_base + router, body, headers: headers),
      skipAuthorization,
      skipLoading,
      millisecondsRequest,
    );
  }

  Future<Response> sendPut({
    required String router,
    dynamic body,
    bool skipAuthorization = false,
    bool skipLoading = false,
    int? millisecondsRequest,
  }) async {
    return _handleRequest(
      (headers) => put(_base + router, body, headers: headers),
      skipAuthorization,
      skipLoading,
      millisecondsRequest,
    );
  }

  Future<Response> sendDelete({
    required String router,
    dynamic body,
    bool skipAuthorization = false,
    bool skipLoading = false,
    int? millisecondsRequest,
  }) async {
    return _handleRequest(
      (headers) => delete(_base + router, headers: headers),
      skipAuthorization,
      skipLoading,
      millisecondsRequest,
    );
  }

  Future<Response> sendGetExternal({
    required String router,
    bool skipLoading = false,
  }) async {
    final ConfigService configService = Get.find<ConfigService>();
    if (!skipLoading) configService.increasseLoadingQueue();
    try {
      return await get(
        router,
        headers: const {'Accept': 'application/json'},
      ).timeout(
        const Duration(seconds: 40),
        onTimeout: () => const Response(
          statusCode: 1501,
          body: {"message": "Tempo de resposta excedido. Tente novamente."},
          statusText: "Timeout",
        ),
      );
    } catch (e) {
      if (kDebugMode) debugPrint('[ApiProvider] erro externo: $e');
      return const Response(
        statusCode: 1500,
        body: {"message": "Falha de conexão. Tente novamente."},
        statusText: "Erro de conexão",
      );
    } finally {
      if (!skipLoading) configService.decreasseLoadingQueue();
    }
  }
}
