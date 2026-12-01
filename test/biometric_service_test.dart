import 'package:app_colabora_unimedjp/app/services/biometric.service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
// ignore: depend_on_referenced_packages
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart'
    show AuthMessages;

/// local_auth falso para o caminho iOS.
class _FakeLocalAuth extends LocalAuthentication {
  _FakeLocalAuth({this.types = const [], this.error, this.passcode = true});

  final List<BiometricType> types;
  final PlatformException? error;
  final bool passcode;
  AuthenticationOptions? lastOptions;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async => types;

  @override
  Future<bool> isDeviceSupported() async => passcode;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<AuthMessages> authMessages = const <AuthMessages>[],
    AuthenticationOptions options = const AuthenticationOptions(),
  }) async {
    lastOptions = options;
    if (error != null) throw error!;
    return true;
  }

  @override
  Future<bool> stopAuthentication() async => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(BiometricService.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late List<MethodCall> calls;

  /// Configura o lado nativo Android simulado.
  void mockAndroid({
    String state = 'available',
    bool hasFace = false,
    bool hasFingerprint = true,
    String authResult = 'success',
    bool deviceSecure = true,
  }) {
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'status':
          return {
            'state': state,
            'hasFace': hasFace,
            'hasFingerprint': hasFingerprint,
            'deviceSecure': deviceSecure,
          };
        case 'authenticate':
        case 'verifyOwner':
          return authResult;
        case 'cancel':
          return null;
      }
      return null;
    });
  }

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  BiometricService android() => BiometricService(isAndroid: true);

  group('Android: só biometria forte', () {
    test('sem biometria forte cadastrada → none (opção escondida)', () async {
      mockAndroid(state: 'noneEnrolled', hasFace: true, hasFingerprint: false);
      final s = android();
      await s.checkBiometrics();
      expect(s.kind.value, BiometricKind.none);
      expect(s.canCheckBiometrics.value, isFalse);
    });

    test('sem hardware forte → none', () async {
      mockAndroid(state: 'noHardware');
      final s = android();
      await s.checkBiometrics();
      expect(s.kind.value, BiometricKind.none);
    });

    test('só sensor facial (forte) → reconhecimento facial', () async {
      mockAndroid(hasFace: true, hasFingerprint: false);
      final s = android();
      await s.checkBiometrics();
      expect(s.kind.value, BiometricKind.face);
      expect(s.label, 'reconhecimento facial');
    });

    test('só digital → digital', () async {
      mockAndroid(hasFace: false, hasFingerprint: true);
      final s = android();
      await s.checkBiometrics();
      expect(s.kind.value, BiometricKind.fingerprint);
      expect(s.label, 'digital');
    });

    test(
      'rosto + digital → biometria (não dá para saber qual é a forte)',
      () async {
        mockAndroid(hasFace: true, hasFingerprint: true);
        final s = android();
        await s.checkBiometrics();
        expect(s.kind.value, BiometricKind.generic);
        expect(s.label, 'biometria');
      },
    );

    test('canal indisponível → none, sem quebrar', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'boom');
      });
      final s = android();
      await s.checkBiometrics();
      expect(s.kind.value, BiometricKind.none);
    });

    Future<(bool, bool, BiometricService)> run(String authResult) async {
      mockAndroid(authResult: authResult);
      final s = android();
      await s.checkBiometrics();
      var ok = false, err = false;
      await s.authenticate(
        onSuccess: () => ok = true,
        onError: () => err = true,
      );
      return (ok, err, s);
    }

    test('sucesso → onSuccess', () async {
      final (ok, err, s) = await run('success');
      expect(ok, isTrue);
      expect(err, isFalse);
      expect(s.lastErrorMessage, isNull);
      expect(calls.last.method, 'authenticate');
      expect(calls.last.arguments['negativeText'], 'Usar senha');
    });

    test('cancelado → onError sem mensagem', () async {
      final (ok, err, s) = await run('cancelled');
      expect(ok, isFalse);
      expect(err, isTrue);
      expect(s.lastErrorMessage, isNull);
    });

    test('lockout → onError com mensagem de muitas tentativas', () async {
      final (_, err, s) = await run('lockout');
      expect(err, isTrue);
      expect(s.lastErrorMessage, contains('Muitas tentativas'));
    });

    test('erro nativo → onError com mensagem genérica', () async {
      final (_, err, s) = await run('error:7');
      expect(err, isTrue);
      expect(s.lastErrorMessage, contains('Entre com usuário e senha'));
    });

    test('sem biometria → onError sem abrir o prompt', () async {
      mockAndroid(state: 'noneEnrolled');
      final s = android();
      await s.checkBiometrics();
      var err = false;
      await s.authenticate(onSuccess: () {}, onError: () => err = true);
      expect(err, isTrue);
      expect(calls.where((c) => c.method == 'authenticate'), isEmpty);
    });
  });

  group('verifyDeviceOwner (etapa de segurança)', () {
    test(
      'Android sem biometria, com PIN: deviceSecure e prompt de PIN',
      () async {
        mockAndroid(state: 'noneEnrolled', authResult: 'success');
        final s = android();
        await s.checkBiometrics();
        expect(s.kind.value, BiometricKind.none);
        expect(s.deviceSecure.value, isTrue);

        expect(await s.verifyDeviceOwner(), isTrue);
        expect(calls.last.method, 'verifyOwner');
        expect(calls.last.arguments['subtitle'], contains('PIN'));
      },
    );

    test('Android sem bloqueio de tela → deviceSecure falso', () async {
      mockAndroid(state: 'noneEnrolled', deviceSecure: false);
      final s = android();
      await s.checkBiometrics();
      expect(s.deviceSecure.value, isFalse);
    });

    test('Android sem o método nativo (app desatualizado) → false', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'verifyOwner') {
          throw MissingPluginException('No implementation found');
        }
        return {'state': 'noneEnrolled', 'deviceSecure': true};
      });
      final s = android();
      await s.checkBiometrics();
      expect(await s.verifyDeviceOwner(), isFalse);
      expect(s.isAuthenticating.value, isFalse);
    });

    test('Android cancelado → false', () async {
      mockAndroid(authResult: 'cancelled');
      final s = android();
      await s.checkBiometrics();
      expect(await s.verifyDeviceOwner(), isFalse);
    });

    test('Android com biometria: subtítulo cita a digital', () async {
      mockAndroid();
      final s = android();
      await s.checkBiometrics();
      await s.verifyDeviceOwner();
      expect(calls.last.arguments['subtitle'], contains('digital'));
    });

    test('iOS sem Face ID, com código: aceita o código do iPhone', () async {
      final auth = _FakeLocalAuth();
      final s = BiometricService(isAndroid: false, auth: auth);
      await s.checkBiometrics();
      expect(s.kind.value, BiometricKind.none);
      expect(s.deviceSecure.value, isTrue);

      expect(await s.verifyDeviceOwner(), isTrue);
      expect(auth.lastOptions!.biometricOnly, isFalse);
    });

    test('iOS sem código → deviceSecure falso', () async {
      final s = BiometricService(
        isAndroid: false,
        auth: _FakeLocalAuth(passcode: false),
      );
      await s.checkBiometrics();
      expect(s.deviceSecure.value, isFalse);
    });
  });

  group('iOS: local_auth', () {
    test('Face ID', () async {
      final s = BiometricService(
        isAndroid: false,
        auth: _FakeLocalAuth(types: [BiometricType.face]),
      );
      await s.checkBiometrics();
      expect(s.kind.value, BiometricKind.face);
      expect(s.label, 'Face ID');
    });

    test('Touch ID', () async {
      final s = BiometricService(
        isAndroid: false,
        auth: _FakeLocalAuth(types: [BiometricType.fingerprint]),
      );
      await s.checkBiometrics();
      expect(s.kind.value, BiometricKind.fingerprint);
      expect(s.label, 'Touch ID');
    });

    test('nada cadastrado → none', () async {
      final s = BiometricService(isAndroid: false, auth: _FakeLocalAuth());
      await s.checkBiometrics();
      expect(s.kind.value, BiometricKind.none);
    });

    test('bloqueado por tentativas → mensagem', () async {
      final s = BiometricService(
        isAndroid: false,
        auth: _FakeLocalAuth(
          types: [BiometricType.face],
          error: PlatformException(code: 'LockedOut'),
        ),
      );
      await s.checkBiometrics();
      var err = false;
      await s.authenticate(onSuccess: () {}, onError: () => err = true);
      expect(err, isTrue);
      expect(s.lastErrorMessage, contains('Muitas tentativas'));
    });

    test('sucesso → onSuccess', () async {
      final s = BiometricService(
        isAndroid: false,
        auth: _FakeLocalAuth(types: [BiometricType.face]),
      );
      await s.checkBiometrics();
      var ok = false;
      await s.authenticate(onSuccess: () => ok = true, onError: () {});
      expect(ok, isTrue);
    });
  });
}
