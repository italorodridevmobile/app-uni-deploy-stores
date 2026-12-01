import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../config/colors/colors.dart';
import '../../../../data/keys/shared_preferences.keys.dart';
import '../../../../data/models/auth/authentication.model.dart';
import '../../../../services/authentication.service.dart';
import '../../../../services/biometric.service.dart';
import '../../../utils/components/alerts/popup_app.component.dart';
import '../../../utils/extensions/app_version_check.dart';
import '../../../utils/extensions/secure_service.dart';
import '../view/widgets/change_password.sheet.dart';
import '../view/widgets/report_problem.sheet.dart';

class LoginController extends GetxController {
  final AuthenticationService authService = Get.find<AuthenticationService>();
  TextEditingController editUserCtrl = TextEditingController();
  TextEditingController editPasswordCtrl = TextEditingController();
  ValueNotifier<String?> errorEvent = ValueNotifier(null);
  ValueNotifier<bool> isLoading = ValueNotifier(false);
  late ScrollController scrollController;

  BiometricService get biometric => Get.find<BiometricService>();

  /// Estado do toggle "Deseja usar biometria?" / botão "Entrar com …".
  final ValueNotifier<bool> biometricEnabled = ValueNotifier(false);

  /// Incrementado quando a ativação falha, para o switch voltar a "Não"
  /// (ele guarda estado interno).
  final ValueNotifier<int> biometricToggleVersion = ValueNotifier(0);

  /// Verificação "arraste para confirmar" (SliderCaptcha) do login por senha.
  final ValueNotifier<bool> captchaVerified = ValueNotifier(false);

  /// Muda a `key` do SliderCaptcha para exigir a verificação de novo.
  final ValueNotifier<int> captchaVersion = ValueNotifier(0);

  /// O captcha só aparece depois de [maxLoginFailures] senhas erradas
  /// seguidas; some depois de verificado e reaparece em [resetCaptcha].
  final ValueNotifier<bool> captchaVisible = ValueNotifier(false);

  /// Senhas erradas (401) seguidas. Persistido: fechar o app não zera.
  final ValueNotifier<int> loginFailures = ValueNotifier(0);

  /// A partir de quantas senhas erradas o quebra-cabeça passa a ser exigido.
  static const maxLoginFailures = 3;

  bool get captchaRequired => loginFailures.value >= maxLoginFailures;

  Future<void> _loadLoginFailures() async {
    try {
      final sp = await SharedPreferences.getInstance();
      loginFailures.value = sp.getInt(LOGIN_FAILED_ATTEMPTS_KEY) ?? 0;
      if (captchaRequired && !captchaVerified.value) resetCaptcha();
    } catch (_) {}
  }

  Future<void> _setLoginFailures(int value) async {
    loginFailures.value = value;
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setInt(LOGIN_FAILED_ATTEMPTS_KEY, value);
    } catch (_) {}
  }

  /// Tempo em que o ✓ fica visível antes de o captcha recolher.
  static const captchaHideDelay = Duration(milliseconds: 500);

  void onCaptchaVerified() {
    captchaVerified.value = true;
    errorEvent.value = null;

    final version = captchaVersion.value;
    Future.delayed(captchaHideDelay, () {
      // Não esconde se, nesse meio-tempo, um novo desafio foi exigido.
      if (captchaVersion.value == version && captchaVerified.value) {
        captchaVisible.value = false;
      }
    });
  }

  /// Quebra-cabeça errado 3 vezes (`SliderCaptcha.maxFailures`): pede a
  /// biometria do aparelho (só prova presença — não faz login nem lê a senha
  /// salva). Aprovada, libera o formulário; recusada ou indisponível, volta a
  /// um desafio novo.
  Future<void> onCaptchaMaxFailures() async {
    final version = captchaVersion.value;
    try {
      await biometric.checkBiometrics();
    } catch (_) {}

    // Sem biometria e sem bloqueio de tela: não há o que validar.
    if (biometric.kind.value == BiometricKind.none &&
        !biometric.deviceSecure.value) {
      resetCaptcha();
      errorEvent.value = 'Muitas tentativas. Resolva o novo desafio.';
      return;
    }

    // Biometria ou, sem ela, o PIN/padrão/senha do aparelho.
    final ok = await biometric.verifyDeviceOwner();
    if (captchaVersion.value != version) return;
    if (ok) {
      onCaptchaVerified();
    } else {
      resetCaptcha();
      errorEvent.value =
          'Não foi possível confirmar sua identidade. Resolva o quebra-cabeça para continuar.';
    }
  }

  /// Texto da etapa de segurança quando as tentativas acabam.
  String get captchaLockedLabel => biometric.kind.value == BiometricKind.none
      ? 'Use o PIN, padrão ou senha do celular para entrar'
      : 'Valide sua biometria para entrar';

  IconData get captchaLockedIcon => biometric.kind.value == BiometricKind.none
      ? Icons.lock_outline_rounded
      : Icons.fingerprint_rounded;

  /// Exige nova verificação (chamado após cada tentativa que falha).
  void resetCaptcha() {
    captchaVerified.value = false;
    captchaVersion.value++;
    captchaVisible.value = true;
  }

  @override
  void onInit() {
    scrollController = ScrollController(
      keepScrollOffset: true,
      initialScrollOffset: 0.0,
    );
    _loadBiometricState();
    _loadLoginFailures();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppVersionChecker.checkVersion();
    });
    super.onInit();
  }

  @override
  void onReady() {
    resetForm();
    // A tela de login sempre abre "parada": nenhum loading herdado de um
    // login anterior.
    setLoading(false);
    authService.isLoading.value = false;
    super.onReady();
  }

  void loginForm() {
    final user = editUserCtrl.text.toLowerCase();
    final password = editPasswordCtrl.text;

    if (user.isEmpty) {
      errorEvent.value = "Campo usuário é obrigatório!";
      return;
    }

    if (password.isEmpty) {
      errorEvent.value = "Campo senha é obrigatório!";
      return;
    }

    if (captchaRequired && !captchaVerified.value) {
      errorEvent.value =
          "Arraste o botão para confirmar que você não é um robô.";
      return;
    }

    sendLogin(userName: user, password: password);
  }

  Future<void> sendLoginWithBiometric() async {
    authService.isLoading.value = true;

    try {
      if (!await SecureStorageService.hasCredentials()) {
        authService.isLoading.value = false;
        errorEvent.value =
            'Entre com usuário e senha uma vez para reativar a biometria.';
        return;
      }
      biometric.authenticate(
        onSuccess: () async {
          // Só lê a senha depois que a biometria foi aprovada.
          try {
            final data = await SecureStorageService.getCredentials();
            sendLogin(userName: data.uToken, password: data.pToken);
          } catch (_) {
            errorEvent.value = 'Entre com usuário e senha.';
          } finally {
            authService.isLoading.value = false;
          }
        },
        onError: () {
          authService.isLoading.value = false;
          final message = biometric.lastErrorMessage;
          if (message != null) errorEvent.value = message;
        },
      );
    } catch (_) {
      authService.isLoading.value = false;
    }
  }

  Future<void> sendLogin({
    required String userName,
    required String password,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();

    errorEvent.value = null;
    setLoading(true);

    final model = AuthenticationModel(
      username: userName.toLowerCase(),
      password: password,
    );

    var outcome = _LoginOutcome.otherError;
    try {
      outcome = await _sendLogin(model, userName, password);
    } catch (e) {
      // Ex.: InitBalanceException quando /users/created falha. Antes a exceção
      // escapava e o spinner ficava ligado para sempre.
      Get.log('LoginController: erro após autenticar: $e', isError: true);
      await authService.clearSession();
      errorEvent.value =
          'Não foi possível carregar seus dados. Tente novamente em instantes.';
    } finally {
      // Sempre desliga o loading — inclusive no sucesso, quando o app já
      // navegou para a home (antes ficava true e reaparecia na volta ao login).
      setLoading(false);
      switch (outcome) {
        case _LoginOutcome.success:
          await _setLoginFailures(0);
        case _LoginOutcome.badCredentials:
          // Senha errada: conta a tentativa. Da 3ª em diante, cada nova
          // tentativa exige o quebra-cabeça (com desafio novo). O usuário
          // digitado é mantido; só a senha é limpa.
          editPasswordCtrl.clear();
          await _setLoginFailures(loginFailures.value + 1);
          if (captchaRequired) {
            resetCaptcha();
            errorEvent.value =
                'Usuário ou senha incorretos. Por segurança, resolva o quebra-cabeça para tentar de novo.';
          }
        case _LoginOutcome.otherError:
          // Rede/servidor: não é culpa do usuário, não conta tentativa.
          editPasswordCtrl.clear();
      }
    }
  }

  Future<_LoginOutcome> _sendLogin(
    AuthenticationModel model,
    String userName,
    String password,
  ) async {
    final Response res = await authService.authenticateAny(model);

    if (res.statusCode == 200 || res.statusCode == 201) {
      var effectivePassword = password;

      if (authService.mustChangeCoopPassword) {
        setLoading(false);

        final newPassword = await ChangePasswordSheet.show(
          Get.context!,
          username: userName.toLowerCase(),
          currentPassword: password,
        );

        if (newPassword == null) {
          await authService.clearSession();
          return _LoginOutcome.otherError;
        }

        effectivePassword = newPassword;
        setLoading(true);
      }

      await authService.validLogin(userName, effectivePassword);
      resetForm();
      return _LoginOutcome.success;
    } else if (res.statusCode == 503) {
      setLoading(false);
      errorEvent.value = 'Aplicativo em manutenção, volte mais tarde.';
    } else if (res.statusCode == 401) {
      setLoading(false);
      errorEvent.value = 'Usuário ou senha incorretos.';
      return _LoginOutcome.badCredentials;
    } else if (res.statusCode == 502) {
      setLoading(false);
      errorEvent.value =
          'Serviço de autenticação indisponível. Tente novamente em instantes.';
    } else {
      setLoading(false);
      Get.log(
        'LoginController: falha no login (status ${res.statusCode ?? 'sem resposta'})',
        isError: true,
      );
      errorEvent.value = res.statusCode == null
          ? 'Não foi possível conectar. Verifique sua internet e tente novamente.'
          : 'Algo saiu errado. Tente novamente em instantes.';
    }
    return _LoginOutcome.otherError;
  }

  /// Liga/desliga o login biométrico.
  ///
  /// Ao ligar, pede uma autenticação de confirmação: só ativa se o aparelho
  /// tiver biometria forte cadastrada e o próprio usuário a validar.
  Future<void> enableBiometric() async {
    final sp = await SharedPreferences.getInstance();
    final isEnabledBiometric = sp.getBool(ACTIVATE_BIOMETRIC_KEY) ?? false;

    if (isEnabledBiometric) {
      await sp.setBool(ACTIVATE_BIOMETRIC_KEY, false);
      // Ao desativar a biometria, a senha salva não tem mais motivo para existir.
      await SecureStorageService.deleteCredentials();
      biometricEnabled.value = false;
      return;
    }

    await biometric.checkBiometrics();
    if (biometric.kind.value == BiometricKind.none) {
      errorEvent.value =
          'Cadastre uma digital ou o reconhecimento facial nas configurações do aparelho para usar a biometria.';
      biometricEnabled.value = false;
      biometricToggleVersion.value++;
      return;
    }

    await biometric.authenticate(
      onSuccess: () async {
        await sp.setBool(ACTIVATE_BIOMETRIC_KEY, true);
        biometricEnabled.value = true;
        errorEvent.value = null;
      },
      onError: () {
        biometricEnabled.value = false;
        biometricToggleVersion.value++;
        errorEvent.value = biometric.lastErrorMessage;
      },
    );
  }

  /// Reavalia a biometria a cada abertura do login (o usuário pode ter
  /// cadastrado ou removido digital/rosto nas configurações do aparelho).
  Future<void> _loadBiometricState() async {
    await biometric.checkBiometrics();
    biometricEnabled.value = await getStatusToggleBiometric();
  }

  /// "Entrar com Face ID", "Entrar com digital", ...
  String get biometricButtonText => 'Entrar com ${biometric.label}';

  Future<bool> getStatusToggleBiometric() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(ACTIVATE_BIOMETRIC_KEY) ?? false;
  }

  void setLoading(bool loading) {
    isLoading.value = loading;
  }

  void resetForm() {
    editUserCtrl.clear();
    editPasswordCtrl.clear();
    errorEvent.value = null;
  }

  Future<void> showDialogForgetPassword(BuildContext context) async {
    await PopupAppComponent.show(
      context,
      titleText: 'Como acessar',
      contentText:
          '• Colaborador\n'
          'Utilize o mesmo usuário e senha que você usa para acessar o Portal GP, a Intranet ou o computador da empresa.\n\n'
          '• Superintendente / Cooperado\n'
          'Utilize o usuário e a senha fornecidos pelo RH.',
      imageUrl: '',
      titleButton: 'Voltar ao login',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.pantone348C,
      fontSizeTitle: 18,
      onPressedConfirm: () {},
      titleSecondaryButton: 'Reportar um problema',
      onPressedSecondary: () {
        ReportProblemSheet.show(
          context,
          initialUsername: editUserCtrl.text.toLowerCase(),
        );
      },
    );
    FocusManager.instance.primaryFocus?.unfocus();
  }
}

enum _LoginOutcome { success, badCredentials, otherError }
