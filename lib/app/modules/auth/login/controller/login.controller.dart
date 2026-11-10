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
import '../enums/login_type.enum.dart';
import '../view/widgets/change_password.sheet.dart';

class LoginController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final AuthenticationService authService = Get.find<AuthenticationService>();
  TextEditingController editUserCtrl = TextEditingController();
  TextEditingController editPasswordCtrl = TextEditingController();
  ValueNotifier<String?> errorEvent = ValueNotifier(null);
  ValueNotifier<bool> isLoading = ValueNotifier(false);
  late ScrollController scrollController;
  late TabController tabController;

  LoginTypeEnum get selectedLoginType => tabController.index == 1
      ? LoginTypeEnum.COOPERADO
      : LoginTypeEnum.COLABORADOR;
  ValueNotifier<int> currentTypeLogin = ValueNotifier(0);

  @override
  void onInit() {
    scrollController = ScrollController(
      keepScrollOffset: true,
      initialScrollOffset: 0.0,
    );
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      currentTypeLogin.value = selectedLoginType.index;
      errorEvent.value = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppVersionChecker.checkVersion();
    });
    super.onInit();
  }

  @override
  void onReady() {
    resetForm();
    super.onReady();
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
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

    sendLogin(userName: user, password: password);
  }

  Future<void> sendLoginWithBiometric() async {
    authService.isLoading.value = true;

    try {
      final data = await SecureStorageService.getCredentials();
      Get.find<BiometricService>().authenticate(
        onSuccess: () {
          sendLogin(userName: data.uToken, password: data.pToken);
          authService.isLoading.value = false;
        },
        onError: () {
          authService.isLoading.value = false;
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

    Response res = selectedLoginType == LoginTypeEnum.COOPERADO
        ? await authService.authenticateCoop(model)
        : await authService.authenticate(model);

    if (res.statusCode == 200 || res.statusCode == 201) {
      var effectivePassword = password;

      if (selectedLoginType == LoginTypeEnum.COOPERADO &&
          authService.mustChangeCoopPassword) {
        setLoading(false);

        final newPassword = await ChangePasswordSheet.show(
          Get.context!,
          username: userName.toLowerCase(),
          currentPassword: password,
        );

        if (newPassword == null) {
          await authService.clearSession();
          return;
        }

        effectivePassword = newPassword;
        setLoading(true);
      }

      await authService.validLogin(userName, effectivePassword);
      resetForm();
    } else if (res.statusCode == 503) {
      setLoading(false);
      errorEvent.value = 'Aplicativo em manutenção, volte mais tarde.';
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
  }

  Future<void> enableBiometric() async {
    final sp = await SharedPreferences.getInstance();
    final isEnabledBiometric = sp.getBool(ACTIVATE_BIOMETRIC_KEY) ?? false;
    await sp.setBool(ACTIVATE_BIOMETRIC_KEY, !isEnabledBiometric);
  }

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
          'Selecione a opção "Colaborador" e utilize o mesmo usuário e senha que você usa para acessar o Portal GP, a Intranet ou o computador da empresa.\n\n'
          '• Superintendente / Cooperado\n'
          'Selecione a opção "Gestão / Cooperado" e utilize o usuário e a senha fornecidos pelo RH.',
      imageUrl: '',
      titleButton: 'Voltar ao login',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.pantone348C,
      fontSizeTitle: 18,
      onPressedConfirm: () {},
    );
    FocusManager.instance.primaryFocus?.unfocus();
  }
}
