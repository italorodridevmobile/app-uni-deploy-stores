import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';

import '../../routers/app_routers.dart';
import '../../services/authentication.service.dart';
import '../../services/config.service.dart';
import '../environments/environment.dart';
import '../environments/environment.prod.dart';
import '../utils/token_validator.dart';

const baseUrl = EnvironmentProd.URL_DNS;

class ApiProvider extends GetConnect {
  @override
  void onInit() {
    super.onInit();
    httpClient.timeout = Duration(seconds: 40);
    httpClient.errorSafety = false;
  }

  Future<Response> _handleRequest(
    Future<Response> Function(Map<String, String> headers) request,
    bool skipAuthorization,
    bool skipLoading,
    int? millisecondsRequest,
  ) async {
    final ConfigService configService = Get.find<ConfigService>();

    const int maxRetries = 5;
    int attempt = 0;
    Response response;

    try {
      if (!skipLoading) {
        configService.increasseLoadingQueue();
      }

      final headers = TokenValidator.getHeaders(
        skipAuthorization: skipAuthorization,
      );

      while (attempt < maxRetries) {
        attempt++;

        response = await request(headers).timeout(
          const Duration(seconds: 40),
          onTimeout: () {
            return const Response(
              statusCode: 1501,
              body: {
                "message": "Tempo de resposta excedido, verifique sua conexão.",
              },
              statusText: "Timeout",
            );
          },
        );

        if (response.statusCode == null) {
          if (attempt < maxRetries) {
            await Future.delayed(
              Duration(milliseconds: millisecondsRequest ?? 500 * attempt),
            );
            continue;
          }

          return const Response(
            statusCode: 1503,
            body: {"message": "Sem resposta do servidor. Tente novamente."},
          );
        }

        if (response.statusCode != 403) {
          return response;
        }

        if (attempt < maxRetries) {
          await Future.delayed(
            Duration(milliseconds: millisecondsRequest ?? 500 * attempt),
          );
        }
      }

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
    } on SocketException catch (_) {
      return const Response(
        statusCode: 1500,
        body: {
          "message": "Falha de conexão. Verifique sua internet (3G/4G/Wi-Fi).",
        },
        statusText: "Erro de conexão",
      );
    } on TimeoutException catch (_) {
      return const Response(
        statusCode: 1501,
        body: {"message": "Tempo de resposta excedido. Tente novamente."},
        statusText: "Timeout",
      );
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
      return Response(
        statusCode: 1503,
        body: {"message": "Erro inesperado: ${e.toString()}"},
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
      (headers) => get(baseUrl + router, headers: headers, query: query),
      skipAuthorization,
      skipLoading,
      millisecondsRequest,
    );
  }

  /// GetConnect's client force-decodes response bodies as UTF-8 text,
  /// which corrupts binary payloads. Use Dio with [dio.ResponseType.bytes]
  /// to fetch raw bytes (e.g. images) intact.
  Future<Uint8List?> sendGetBytes({
    required String router,
    bool skipAuthorization = false,
  }) async {
    try {
      final headers = TokenValidator.getHeaders(
        skipAuthorization: skipAuthorization,
      );

      final response = await dio.Dio().get<List<int>>(
        baseUrl + router,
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

  /// [extraHeaders] é somado aos headers de autenticação (ex.: `Idempotency-Key`).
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
        baseUrl + router,
        body,
        headers: {...headers, ...?extraHeaders},
      ),
      skipAuthorization,
      skipLoading,
      millisecondsRequest,
    );
  }

  /// Envia [FormData] (multipart). Remove o `Content-Type: application/json`
  /// padrão do [TokenValidator]: como os headers informados são aplicados
  /// depois dos do GetConnect, ele sobrescreveria o
  /// `multipart/form-data; boundary=...` e o backend não leria as partes.
  Future<Response> sendPostMultipart({
    required String router,
    required FormData body,
    bool skipLoading = false,
  }) async {
    return _handleRequest(
      (headers) => post(
        baseUrl + router,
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
        baseUrl + router,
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
      (headers) => patch(baseUrl + router, body, headers: headers),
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
      (headers) => put(baseUrl + router, body, headers: headers),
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
      (headers) => delete(baseUrl + router, headers: headers),
      skipAuthorization,
      skipLoading,
      millisecondsRequest,
    );
  }

  Future<Response> sendPostExternal({
    required String router,
    required Map<String, String> headers,
    dynamic body,
    bool skipAuthorization = false,
    bool skipLoading = false,
  }) async {
    return post(router, body, headers: headers);
  }

  Future<Response> sendGetExternal({
    required String router,
    dynamic body,
    bool skipAuthorization = false,
    bool skipLoading = false,
    int? millisecondsRequest,
  }) async {
    return _handleRequest(
      (headers) => get(router, headers: headers),
      skipAuthorization,
      skipLoading,
      millisecondsRequest,
    );
  }
}
