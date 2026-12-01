import 'package:app_colabora_unimedjp/app/data/keys/shared_preferences.keys.dart';
import 'package:app_colabora_unimedjp/app/modules/auth/login/controller/login.controller.dart';
import 'package:app_colabora_unimedjp/app/services/authentication.service.dart';
import 'package:app_colabora_unimedjp/app/services/biometric.service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Responde sempre 401 (senha errada), sem rede.
class _WrongPasswordAuth extends AuthenticationService {
  int calls = 0;

  @override
  Future<Response> authenticateAny(model) async {
    calls++;
    return const Response(statusCode: 401);
  }
}

/// Biometria falsa: sem canal nativo nem local_auth.
class _FakeBiometric extends BiometricService {
  _FakeBiometric({
    this.available = true,
    this.secure = true,
    this.approve = true,
  }) : super(isAndroid: true);

  final bool available; // biometria cadastrada
  final bool secure; // PIN/padrão/senha configurados
  final bool approve;
  int authCalls = 0;

  @override
  Future<void> checkBiometrics() async {
    kind.value = available ? BiometricKind.fingerprint : BiometricKind.none;
    canCheckBiometrics.value = available;
    deviceSecure.value = secure;
  }

  @override
  Future<bool> verifyDeviceOwner() async {
    authCalls++;
    return approve;
  }
}

void main() {
  late LoginController controller;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
    Get.put(AuthenticationService());
    // Sem Get.put: não dispara onInit (checagem de versão, biometria).
    controller = LoginController();
  });

  tearDown(Get.reset);

  /// Controller com um backend que sempre responde 401.
  _WrongPasswordAuth useWrongPassword() {
    Get.reset();
    Get.testMode = true;
    final auth = _WrongPasswordAuth();
    Get.put<AuthenticationService>(auth);
    controller = LoginController();
    return auth;
  }

  Future<void> tryLogin(
    WidgetTester tester, {
    String password = 'errada',
  }) async {
    controller.editUserCtrl.text = 'joao.silva';
    controller.editPasswordCtrl.text = password;
    controller.loginForm();
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
  }

  testWidgets('ao abrir, mostra o formulário (sem quebra-cabeça)', (
    tester,
  ) async {
    expect(controller.captchaVisible.value, isFalse);
    expect(controller.captchaRequired, isFalse);
  });

  testWidgets('1ª e 2ª senha errada: só limpa a senha, sem quebra-cabeça', (
    tester,
  ) async {
    final auth = useWrongPassword();

    await tryLogin(tester);
    await tryLogin(tester);

    expect(auth.calls, 2); // enviou sem exigir verificação
    expect(controller.loginFailures.value, 2);
    expect(controller.captchaVisible.value, isFalse);
    expect(controller.editUserCtrl.text, 'joao.silva');
    expect(controller.editPasswordCtrl.text, isEmpty);
    expect(controller.errorEvent.value, 'Usuário ou senha incorretos.');
  });

  testWidgets('3ª senha errada: aparece o quebra-cabeça', (tester) async {
    useWrongPassword();
    for (var i = 0; i < 3; i++) {
      await tryLogin(tester);
    }

    expect(controller.loginFailures.value, 3);
    expect(controller.captchaRequired, isTrue);
    expect(controller.captchaVisible.value, isTrue);
    expect(controller.captchaVerified.value, isFalse);
    expect(controller.isLoading.value, isFalse);
    expect(controller.errorEvent.value, contains('resolva o quebra-cabeça'));
  });

  testWidgets('depois da 3ª, não envia sem resolver; resolvido, envia e '
      'errar de novo pede outro desafio', (tester) async {
    final auth = useWrongPassword();
    for (var i = 0; i < 3; i++) {
      await tryLogin(tester);
    }

    await tryLogin(tester);
    expect(auth.calls, 3); // bloqueado pela etapa de segurança

    final version = controller.captchaVersion.value;
    controller.onCaptchaVerified();
    await tester.pump(LoginController.captchaHideDelay);
    expect(controller.captchaVisible.value, isFalse); // formulário

    await tryLogin(tester);
    expect(auth.calls, 4);
    expect(controller.captchaVisible.value, isTrue);
    expect(controller.captchaVersion.value, version + 1);
  });

  testWidgets('contagem salva: reabrir o login com 3 erros já exige o '
      'quebra-cabeça', (tester) async {
    SharedPreferences.setMockInitialValues({LOGIN_FAILED_ATTEMPTS_KEY: 3});
    Get.reset();
    Get.testMode = true;
    Get.put(AuthenticationService());
    Get.put<BiometricService>(_FakeBiometric());
    final c = Get.put(LoginController()); // roda onInit
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }

    expect(c.loginFailures.value, 3);
    expect(c.captchaVisible.value, isTrue);
    Get.delete<LoginController>(force: true);
  });

  testWidgets('verificado: some após o ✓', (tester) async {
    controller.resetCaptcha();
    controller.onCaptchaVerified();
    expect(controller.captchaVerified.value, isTrue);
    expect(controller.captchaVisible.value, isTrue); // ✓ ainda visível

    await tester.pump(LoginController.captchaHideDelay);
    expect(controller.captchaVisible.value, isFalse);
  });

  group('3 erros no quebra-cabeça → biometria do aparelho', () {
    _FakeBiometric putBiometric({
      bool available = true,
      bool secure = true,
      bool approve = true,
    }) {
      final fake = _FakeBiometric(
        available: available,
        secure: secure,
        approve: approve,
      );
      Get.put<BiometricService>(fake);
      return fake;
    }

    testWidgets('biometria aprovada libera o formulário', (tester) async {
      final fake = putBiometric();
      await controller.onCaptchaMaxFailures();

      expect(fake.authCalls, 1);
      expect(controller.captchaVerified.value, isTrue);
      await tester.pump(LoginController.captchaHideDelay);
      expect(controller.captchaVisible.value, isFalse);
    });

    testWidgets('biometria recusada traz novo desafio com mensagem', (
      tester,
    ) async {
      putBiometric(approve: false);
      final version = controller.captchaVersion.value;
      await controller.onCaptchaMaxFailures();
      await tester.pump(LoginController.captchaHideDelay);

      expect(controller.captchaVerified.value, isFalse);
      expect(controller.captchaVisible.value, isTrue);
      expect(controller.captchaVersion.value, version + 1);
      expect(
        controller.errorEvent.value,
        startsWith('Não foi possível confirmar sua identidade'),
      );
    });

    testWidgets('sem biometria, PIN/padrão aprovado libera o formulário', (
      tester,
    ) async {
      final fake = putBiometric(available: false);
      await controller.biometric.checkBiometrics();
      expect(
        controller.captchaLockedLabel,
        'Use o PIN, padrão ou senha do celular para entrar',
      );

      await controller.onCaptchaMaxFailures();
      expect(fake.authCalls, 1);
      expect(controller.captchaVerified.value, isTrue);
      await tester.pump(LoginController.captchaHideDelay);
      expect(controller.captchaVisible.value, isFalse);
    });

    testWidgets('sem biometria, PIN/padrão cancelado traz novo desafio', (
      tester,
    ) async {
      putBiometric(available: false, approve: false);
      final version = controller.captchaVersion.value;
      await controller.onCaptchaMaxFailures();

      expect(controller.captchaVerified.value, isFalse);
      expect(controller.captchaVersion.value, version + 1);
    });

    testWidgets('com biometria, o rótulo pede a biometria', (tester) async {
      putBiometric();
      await controller.biometric.checkBiometrics();
      expect(controller.captchaLockedLabel, 'Valide sua biometria para entrar');
    });

    testWidgets('sem biometria e sem bloqueio de tela: novo desafio', (
      tester,
    ) async {
      final fake = putBiometric(available: false, secure: false);
      final version = controller.captchaVersion.value;
      await controller.onCaptchaMaxFailures();

      expect(fake.authCalls, 0);
      expect(controller.captchaVerified.value, isFalse);
      expect(controller.captchaVersion.value, version + 1);
      expect(controller.errorEvent.value, startsWith('Muitas tentativas'));
    });
  });

  testWidgets('reset durante a espera do ✓ não esconde o novo desafio', (
    tester,
  ) async {
    controller.onCaptchaVerified();
    controller.resetCaptcha();

    await tester.pump(LoginController.captchaHideDelay);
    expect(controller.captchaVisible.value, isTrue);
  });
}
