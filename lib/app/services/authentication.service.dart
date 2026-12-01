import 'dart:convert';

import 'package:app_colabora_unimedjp/app/data/keys/shared_preferences.keys.dart';
import 'package:app_colabora_unimedjp/app/data/models/auth/authentication.model.dart';
import 'package:app_colabora_unimedjp/app/data/models/auth/authentication_response.model.dart';
import 'package:app_colabora_unimedjp/app/data/models/auth/user_session.model.dart';
import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:app_colabora_unimedjp/app/data/repository/auth/login.repository.dart';
import 'package:app_colabora_unimedjp/app/data/repository/game/coins.repository.dart';
import 'package:app_colabora_unimedjp/app/data/utils/statuscode_validator.dart';
import 'package:app_colabora_unimedjp/app/modules/auth/login/enums/user_created_type.enum.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/update-profile/view/update_profile.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/secure_service.dart';
import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:app_colabora_unimedjp/app/services/biometric.service.dart';
import 'package:app_colabora_unimedjp/app/services/checkin.services.dart';
import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:app_colabora_unimedjp/app/services/profile.service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthenticationException implements Exception {
  final String message;
  AuthenticationException(this.message);
}

class InitBalanceException implements Exception {
  final String message;
  InitBalanceException(this.message);

  @override
  String toString() => 'InitBalanceException: $message';
}

class AuthenticationService extends GetxService {
  final LoginRepository _repo = LoginRepository();
  final CoinsRepository _coinsRepository = CoinsRepository();
  final ApiProvider api = ApiProvider();

  late SharedPreferences sp;

  AuthenticationResponseModel? tokenObject;
  final userSession = ValueNotifier<UserSession?>(null);
  final isLoading = ValueNotifier<bool>(false);

  bool mustChangeCoopPassword = false;

  Future<AuthenticationService> init() async {
    sp = await SharedPreferences.getInstance();
    await _loadToken();
    _loadUser();
    return this;
  }

  /// O JWT fica no armazenamento seguro (Keystore/Keychain), não em
  /// SharedPreferences, que é texto puro no disco e entra em backups.
  Future<void> _loadToken() async {
    String? tokenString = await SecureStorageService.getSessionToken();

    // Migração: versões anteriores gravavam o token em SharedPreferences.
    final legacy = sp.getString(TOKEN_KEY);
    if (legacy != null) {
      tokenString ??= legacy;
      await sp.remove(TOKEN_KEY);
      await SecureStorageService.saveSessionToken(tokenString);
    }

    if (tokenString == null) return;

    try {
      final token = AuthenticationResponseModel.fromMap(
        jsonDecode(tokenString),
      );
      if (token.dateExpires.isAfter(DateTime.now())) {
        tokenObject = token;
      } else {
        await SecureStorageService.deleteSessionToken();
      }
    } catch (_) {
      await SecureStorageService.deleteSessionToken();
    }
  }

  void _loadUser() {
    final userJson = sp.getString(USER_KEY);
    if (userJson != null) {
      userSession.value = UserSession.fromJson(userJson);
    }
  }

  Future<Response> authenticate(AuthenticationModel model) async {
    final res = await _repo.authenticate(model);

    if (_isSuccess(res.statusCode)) {
      tokenObject = AuthenticationResponseModel.fromJson(res.body);
      await _persistToken();
    }

    return res;
  }

  Future<Response> authenticateCoop(AuthenticationModel model) async {
    final res = await _repo.authenticateCoop(model);

    if (_isSuccess(res.statusCode)) {
      tokenObject = AuthenticationResponseModel.fromJson(res.body);
      mustChangeCoopPassword = tokenObject!.mustChangePassword;
      await _persistToken();
    }

    return res;
  }

  Future<Response> authenticateAny(AuthenticationModel model) async {
    mustChangeCoopPassword = false;
    final res = await authenticate(model);
    if (res.statusCode != 401) return res;
    return authenticateCoop(model);
  }

  Future<Response> changeCooperadoPassword({
    required String username,
    required String currentPassword,
    required String newPassword,
  }) async {
    final res = await _repo.changeCooperadoPassword(
      username: username.toLowerCase(),
      currentPassword: currentPassword,
      newPassword: newPassword,
    );

    if (_isSuccess(res.statusCode)) {
      mustChangeCoopPassword = false;
    }

    return res;
  }

  Future<Response> reportProblem({
    required String username,
    String? contact,
    required String description,
    String? platform,
    String? appVersion,
  }) {
    return _repo.reportProblem(
      username: username.toLowerCase(),
      contact: contact,
      description: description,
      platform: platform,
      appVersion: appVersion,
    );
  }

  bool _isSuccess(int? statusCode) => statusCode == 200 || statusCode == 201;

  Future<void> _persistToken() async {
    if (tokenObject != null) {
      await SecureStorageService.saveSessionToken(
        jsonEncode(tokenObject!.toMap()),
      );
    }
  }

  Future<void> logout() async {
    // Dispara o logout no servidor já com o token atual (os headers são
    // montados de forma síncrona no início da chamada), mas NÃO prende a
    // navegação nele: com backend/Keycloak lento o usuário ficava esperando
    // até o timeout para sair.
    final Future<void> serverLogout = _repo
        .logout()
        .then<void>((_) {}, onError: (_) {})
        .timeout(const Duration(seconds: 10), onTimeout: () {});

    await clearSession();
    isLoading.value = false;

    // offAllNamed (e não offAndToNamed): limpa a pilha inteira, então nenhuma
    // tela antiga — inclusive um login anterior com o controller ainda em
    // "carregando" — sobrevive ao logout.
    Get.offAllNamed(RoutesApp.LOGIN);

    await serverLogout;
  }

  Future<void> clearSession() async {
    tokenObject = null;
    mustChangeCoopPassword = false;
    await SecureStorageService.deleteSessionToken();
    await sp.remove(TOKEN_KEY);
    await sp.remove(USER_KEY);

    Get.find<ProfileService>().dataProfile.value = null;
    Get.find<ProfileService>().dataProfileCoop.value = null;
  }

  Future<UserSession> _resolveUserSession(String userId) async {
    final res = await _coinsRepository.initBalance(userId);

    await AuthStatusCode.getStatus(res, (data) async {
      final session = UserSession.fromMap(res.body);
      userSession.value = session;
      await sp.setString(USER_KEY, session.toJson());
    }, (error) => throw InitBalanceException(
          "Erro ao validar usuário (/users/created → HTTP ${res.statusCode})",
        ));

    final session = userSession.value;
    if (session == null) {
      throw InitBalanceException(
        "Sessão inválida (/users/created → HTTP ${res.statusCode})",
      );
    }

    return session;
  }

  String _homeRouteFor(UserCreatedTypeEnum userType) =>
      userType == UserCreatedTypeEnum.COLABORADOR
      ? RoutesApp.TABS_MENU_COLLABORATOR
      : RoutesApp.TABS_MENU_PJ;

  String _introRouteFor(UserCreatedTypeEnum userType) =>
      userType == UserCreatedTypeEnum.COLABORADOR
      ? RoutesApp.INTRO_APP
      : RoutesApp.INTRO_APP_PJ;

  void _navigateAfterLogin(UserCreatedTypeEnum userType) {
    final introSeen = sp.getBool(INTRO_APP_VIEW_KEY) ?? false;

    if (!introSeen) {
      Get.toNamed(_introRouteFor(userType));
      return;
    }

    if (userType == UserCreatedTypeEnum.COLABORADOR &&
        _pendingFirstCheckInToday()) {
      Get.offAndToNamed(RoutesApp.CHECKIN);
      return;
    }

    Get.offAndToNamed(_homeRouteFor(userType));
  }

  bool _pendingFirstCheckInToday() =>
      Get.find<CheckInsService>().checkInsDay.isEmpty;

  Future<void> checkBiometricAndNavigate() async {
    final enabled = sp.getBool(ACTIVATE_BIOMETRIC_KEY) ?? false;

    if (enabled) {
      await _validateBiometric();
    } else {
      Get.toNamed(RoutesApp.LOGIN);
    }
  }

  Future<bool> getStatusToggleBiometric() async {
    return sp.getBool(ACTIVATE_BIOMETRIC_KEY) ?? false;
  }

  Future<void> _validateBiometric() async {
    setLoading(true);

    final biometric = Get.find<BiometricService>();

    biometric.authenticate(
      onSuccess: authenticateBiometric,
      onError: () {
        setLoading(false);
        Get.toNamed(RoutesApp.LOGIN);
      },
    );
  }

  Future<void> authenticateBiometric() async {
    try {
      setLoading(true);

      final data = await SecureStorageService.getCredentials();

      final res = await authenticateAny(
        AuthenticationModel(username: data.uToken, password: data.pToken),
      );

      if (_isSuccess(res.statusCode)) {
        await validLogin(data.uToken, data.pToken);
      } else {
        // Senha salva não vale mais (trocada em outro canal): descarta para
        // não continuar tentando login com credencial inválida.
        if (res.statusCode == 401) {
          await SecureStorageService.deleteCredentials();
        }
        Get.toNamed(RoutesApp.LOGIN);
      }
    } catch (_) {
      Get.toNamed(RoutesApp.LOGIN);
    } finally {
      setLoading(false);
    }
  }

  Future<void> validLogin(String userName, String password) async {
    await _saveCredentialsIfBiometricEnabled(userName, password);

    final session = await _resolveUserSession(userName.toLowerCase());
    Get.find<ConfigService>().initOneSignal(userName.toLowerCase());

    if (session.userType == UserCreatedTypeEnum.COLABORADOR) {
      await loadData();
      await checkJanuaryFirst(
        goToUpdatePage: () {
          Get.to(() => UpdateProfilePage(isInitApp: true));
          setLoading(false);
        },
        goToHomePage: () {
          _navigateAfterLogin(session.userType);
          setLoading(false);
        },
      );
    } else {
      await Get.find<ProfileService>().loadDataProfileCoop();
      _navigateAfterLogin(session.userType);
      setLoading(false);
    }
  }

  Future<void> _saveCredentialsIfBiometricEnabled(
    String userName,
    String password,
  ) async {
    final isEnabledBiometric = await getStatusToggleBiometric();
    if (isEnabledBiometric) {
      await SecureStorageService.saveCredentials(
        userName: userName,
        password: password,
      );
    }
  }

  Future<void> checkJanuaryFirst({
    required VoidCallback goToUpdatePage,
    required VoidCallback goToHomePage,
  }) async {
    final now = DateTime.now();

    if (now.month != 3) {
      goToHomePage();
      return;
    }

    final sp = await SharedPreferences.getInstance();

    final key = '$UPDATE_PROFILE_PERIOD${now.year}';
    final alreadyOpened = sp.getBool(key) ?? false;

    if (!alreadyOpened) {
      goToUpdatePage();
    } else {
      goToHomePage();
    }
  }

  Future<void> loadData() async {
    try {
      final ProfileService profileService = Get.find<ProfileService>();
      final CheckInsService checkInService = Get.find<CheckInsService>();

      await Future.wait([
        profileService.loadDataProfile(),
        checkInService.getAllCheckInsDay(),
      ]);
    } catch (e) {}
  }

  void setLoading(bool value) {
    isLoading.value = value;
  }
}
