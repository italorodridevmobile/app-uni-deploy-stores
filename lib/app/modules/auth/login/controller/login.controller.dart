import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../config/colors/colors.dart';
import '../../../../data/keys/shared_preferences.keys.dart';
import '../../../../data/models/auth/authentication.model.dart';
import '../../../../services/authentication.service.dart';
import '../../../../services/biometric.service.dart';
import '../../../../services/checkin.services.dart';
import '../../../../services/profile.service.dart';
import '../../../utils/components/alerts/popup_app.component.dart';
import '../../../utils/extensions/app_version_check.dart';
import '../../../utils/extensions/secure_service.dart';
import '../enums/login_type.enum.dart';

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

  @override
  void onInit() {
    scrollController = ScrollController(
      keepScrollOffset: true,
      initialScrollOffset: 0.0,
    );
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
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

  loginForm() {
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

  sendLoginWithBiometric() async {
    authService.isLoading.value = true;
    await SecureStorageService.getCredentials().then(
      (data) async {
        Get.find<BiometricService>().authenticate(
          onSuccess: () {
            sendLogin(userName: data.uToken, password: data.pToken);
            authService.isLoading.value = false;
          },
          onError: () {
            authService.isLoading.value = false;
          },
        );
      },
      onError: (error) {
        Exception(error);
      },
    );
  }

  sendLogin({required String userName, required String password}) async {
    FocusManager.instance.primaryFocus?.unfocus();

    errorEvent.value = null;
    setLoading(true);

    final model = AuthenticationModel(
      username: userName.toLowerCase(),
      password: password,
    );

    Response res = selectedLoginType == LoginTypeEnum.COOPERADO
        ? await authService.authenticateCooperado(model)
        : await authService.authenticate(model);

    if (res.statusCode == 200 || res.statusCode == 201) {
      await authService.validLogin(userName, password);
      resetForm();
    } else {
      setLoading(false);
      if (res.statusCode == null) {
        errorEvent.value = 'Algo saiu errado, tente novamente: Erro 2254';
      } else {
        errorEvent.value =
            'Algo saiu errado, tente novamente: Erro ${res.statusCode}';
      }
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
    } catch (e) {
      Exception(e);
    }
  }

  enableBiometric() async {
    SharedPreferences sp = await SharedPreferences.getInstance();
    bool? isEnabledBiometric = sp.getBool(ACTIVATE_BIOMETRIC_KEY);

    if (isEnabledBiometric != null && isEnabledBiometric == true) {
      sp.setBool(ACTIVATE_BIOMETRIC_KEY, false);
    } else {
      sp.setBool(ACTIVATE_BIOMETRIC_KEY, true);
    }
  }

  Future<bool> getStatusToggleBiometric() async {
    SharedPreferences sp = await SharedPreferences.getInstance();
    bool? isEnabledBiometric = sp.getBool(ACTIVATE_BIOMETRIC_KEY);
    return isEnabledBiometric ?? false;
  }

  setLoading(bool loading) {
    isLoading.value = loading;
  }

  resetForm() {
    editUserCtrl.clear();
    editPasswordCtrl.clear();
    errorEvent.value = null;
  }

  showDialogForgetPassword(BuildContext context) {
    PopupAppComponent.show(
      context,
      titleText: 'Esqueci minha senha',
      contentText:
          'Use os mesmos dados que você \n já usa no portal GP, intranet ou \n no computador da empresa  \n para acessar o app. \n\n Se não conseguir acessar, \n fale com sua liderança.',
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
