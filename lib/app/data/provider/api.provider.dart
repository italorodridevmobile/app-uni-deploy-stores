import 'dart:async';
import 'dart:io';
import 'package:app_colabora_unimedjp/app/data/environments/environment.prod.dart';
import 'package:get/get.dart';

import '../../routers/app_routers.dart';
import '../../services/authentication.service.dart';
import '../../services/config.service.dart';
import '../environments/environment.dart';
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

  Future<Response> sendPost({
    required String router,
    dynamic body,
    bool skipAuthorization = false,
    bool skipLoading = false,
    int? millisecondsRequest,
  }) async {
    return _handleRequest(
      (headers) => post(baseUrl + router, body, headers: headers),
      skipAuthorization,
      skipLoading,
      millisecondsRequest,
    );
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
