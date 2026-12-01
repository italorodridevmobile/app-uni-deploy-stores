import 'dart:io' show Platform;

import 'package:app_colabora_unimedjp/app/modules/utils/components/text_app.component.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

enum BiometricKind { face, fingerprint, generic, none }

class BiometricService extends GetxService {
  BiometricService({
    LocalAuthentication? auth,
    @visibleForTesting bool? isAndroid,
    @visibleForTesting MethodChannel? channel,
  }) : _auth = auth ?? LocalAuthentication(),
       _isAndroid = isAndroid ?? Platform.isAndroid,
       _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'br.com.unimedjp.colabora/biometric';

  final LocalAuthentication _auth;
  final bool _isAndroid;
  final MethodChannel _channel;

  final Rx<BiometricKind> kind = BiometricKind.none.obs;
  RxBool canCheckBiometrics = false.obs;
  RxBool isAuthenticating = false.obs;
  RxString messageAuthorized =
      'Entre utilizando sua identificação facial ou digital'.obs;

  String? lastErrorMessage;

  @override
  Future<void> onInit() async {
    super.onInit();
    await checkBiometrics();
  }

  Future<BiometricService> init() async {
    return this;
  }

  String get label {
    switch (kind.value) {
      case BiometricKind.face:
        return _isAndroid ? 'reconhecimento facial' : 'Face ID';
      case BiometricKind.fingerprint:
        return _isAndroid ? 'digital' : 'Touch ID';
      case BiometricKind.generic:
      case BiometricKind.none:
        return 'biometria';
    }
  }

  static String _withArticle(String label) =>
      label == 'reconhecimento facial' ? 'o $label' : 'a $label';

  Future<BiometricKind> availableKind() async {
    try {
      return _isAndroid ? await _androidKind() : await _iosKind();
    } catch (e) {
      if (kDebugMode) debugPrint('[BiometricService] availableKind: $e');
      return BiometricKind.none;
    }
  }

  Future<BiometricKind> _androidKind() async {
    final status = await _channel.invokeMapMethod<String, dynamic>('status');
    if (status == null || status['state'] != 'available') {
      return BiometricKind.none;
    }
    final hasFace = status['hasFace'] == true;
    final hasFingerprint = status['hasFingerprint'] == true;
    if (hasFace && !hasFingerprint) return BiometricKind.face;
    if (hasFingerprint && !hasFace) return BiometricKind.fingerprint;
    return BiometricKind.generic;
  }

  Future<BiometricKind> _iosKind() async {
    final types = await _auth.getAvailableBiometrics();
    if (types.contains(BiometricType.face)) return BiometricKind.face;
    if (types.contains(BiometricType.fingerprint)) {
      return BiometricKind.fingerprint;
    }
    if (types.isNotEmpty) return BiometricKind.generic;
    return BiometricKind.none;
  }

  final RxBool deviceSecure = false.obs;

  Future<void> checkBiometrics() async {
    kind.value = await availableKind();
    canCheckBiometrics.value = kind.value != BiometricKind.none;
    deviceSecure.value = await _isDeviceSecure();
  }

  Future<bool> _isDeviceSecure() async {
    try {
      if (_isAndroid) {
        final status = await _channel.invokeMapMethod<String, dynamic>(
          'status',
        );
        return status?['deviceSecure'] == true;
      }
      return await _auth.isDeviceSupported();
    } catch (e) {
      if (kDebugMode) debugPrint('[BiometricService] deviceSecure: $e');
      return false;
    }
  }

  Future<bool> verifyDeviceOwner() async {
    lastErrorMessage = null;
    isAuthenticating.value = true;
    try {
      if (_isAndroid) {
        final result = await _channel.invokeMethod<String>('verifyOwner', {
          'title': 'Verificação de identidade',
          'subtitle': canCheckBiometrics.value
              ? 'Use ${_withArticle(label)} ou o bloqueio do aparelho'
              : 'Use o PIN, padrão ou senha do aparelho',
        });
        return result == 'success';
      }
      return await _auth.authenticate(
        localizedReason: 'Confirme que é você para continuar.',
        options: const AuthenticationOptions(
          biometricOnly: false, // sem Face ID, pede o código do iPhone
          stickyAuth: true,
          useErrorDialogs: false,
        ),
        authMessages: const <AuthMessages>[
          IOSAuthMessages(cancelButton: 'Cancelar'),
        ],
      );
    } catch (e) {
      if (kDebugMode) debugPrint('[BiometricService] verifyDeviceOwner: $e');
      return false;
    } finally {
      isAuthenticating.value = false;
    }
  }

  Future<void> authenticate({
    required Function onSuccess,
    required Function onError,
  }) async {
    lastErrorMessage = null;

    if (!canCheckBiometrics.value) {
      lastErrorMessage =
          'Biometria indisponível neste aparelho. Entre com usuário e senha.';
      onError();
      return;
    }

    isAuthenticating.value = true;
    messageAuthorized.value = 'Aguardando sua validação';

    final bool ok = _isAndroid
        ? await _authenticateAndroid()
        : await _authenticateIos();

    isAuthenticating.value = false;

    if (ok) {
      onSuccess();
    } else {
      messageAuthorized.value =
          lastErrorMessage ??
          'Você pode tentar novamente ou entrar com usuário e senha.';
      onError();
    }
  }

  Future<bool> _authenticateAndroid() async {
    try {
      final result = await _channel.invokeMethod<String>('authenticate', {
        'title': 'Verificação de identidade',
        'subtitle': 'Use ${_withArticle(label)} ou o bloqueio do aparelho',
        'negativeText': 'Usar senha',
      });
      switch (result) {
        case 'success':
          return true;
        case 'cancelled':
          return false;
        case 'lockout':
          lastErrorMessage = 'Muitas tentativas. Entre com usuário e senha.';
          return false;
        default:
          lastErrorMessage =
              'Não foi possível validar a biometria. Entre com usuário e senha.';
          return false;
      }
    } on PlatformException catch (e) {
      if (kDebugMode) debugPrint('[BiometricService] android: $e');
      lastErrorMessage =
          'Não foi possível validar a biometria. Entre com usuário e senha.';
      return false;
    }
  }

  Future<bool> _authenticateIos() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Precisamos validar sua identidade.',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
        authMessages: const <AuthMessages>[
          IOSAuthMessages(
            cancelButton: 'Cancelar',
            goToSettingsButton: 'Configurações',
            goToSettingsDescription: 'Configure sua biometria',
          ),
        ],
      );
    } on PlatformException catch (e) {
      if (e.code == 'LockedOut' || e.code == 'PermanentlyLockedOut') {
        lastErrorMessage = 'Muitas tentativas. Entre com usuário e senha.';
      } else {
        lastErrorMessage = 'Entre com usuário e senha.';
      }
      await cancelAuthentication();
      return false;
    }
  }

  Future<void> cancelAuthentication() async {
    try {
      if (_isAndroid) {
        await _channel.invokeMethod<void>('cancel');
      } else {
        await _auth.stopAuthentication();
      }
    } catch (_) {}
    isAuthenticating.value = false;
    messageAuthorized.value =
        'Você pode tentar novamente ou entrar com usuário e senha.';
  }
}
