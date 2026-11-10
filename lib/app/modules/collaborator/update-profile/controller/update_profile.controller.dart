import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../data/keys/shared_preferences.keys.dart';
import '../../../../data/models/auth/ticket.model.dart';
import '../../../../data/models/collaborator/brasil_cep.model.dart';
import '../../../../data/models/collaborator/profile.model.dart';
import '../../../../data/repository/collaborator/tickets.repository.dart';
import '../../../../data/repository/collaborator/update_profile.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../../routers/app_routers.dart';
import '../../../../services/config.service.dart';
import '../../../../services/ocr_service.service.dart';
import '../../../../services/process_image.service.dart';
import '../../../../services/profile.service.dart';
import '../../../utils/components/alerts/popup_app.component.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../enums/status_ticket.enum.dart';
import '../view/update_finish.dart';

class UpdateProfileController extends GetxController {
  final ConfigService configService = Get.find<ConfigService>();
  final ProcessImageService processImageService =
      Get.find<ProcessImageService>();
  final OcrService ocrService = Get.find<OcrService>();
  final UpdateRepository repo = UpdateRepository();
  final TicketsRepository ticketsRepo = TicketsRepository();

  final TextEditingController editTextCepCtrl = TextEditingController();
  final TextEditingController editTextRoadCtrl = TextEditingController();
  final TextEditingController editTextDistrictCtrl = TextEditingController();
  final TextEditingController editTextStateCtrl = TextEditingController();
  final TextEditingController editTextCityCtrl = TextEditingController();
  final TextEditingController editTextComplementCtrl = TextEditingController();
  final TextEditingController editTextNumberCtrl = TextEditingController();
  final TextEditingController editTextPhoneCtrl = TextEditingController();

  final ValueNotifier<BrasilCepModel?> apiCepData = ValueNotifier(null);
  final ValueNotifier<File?> previewPhotoFile = ValueNotifier(null);
  final ValueNotifier<dynamic> photoBase64 = ValueNotifier(null);
  final ValueNotifier<File?> previewDocFile = ValueNotifier(null);
  final ValueNotifier<dynamic> docBase64 = ValueNotifier(null);
  final ValueNotifier<String> ticketEvent = ValueNotifier('');

  final Rx<bool> loadContent = false.obs;
  bool isUpdateAllProfile = false;
  bool _sendingTicket = false;
  RxBool isLoading = false.obs;

  ProfileService getDataProfile() {
    return Get.find<ProfileService>();
  }

  Future<bool> checkAndHandleRecentTicket(String type) async {
    final lastDate = await getLastTicketDateByType(type);

    if (lastDate == null) return false;

    final difference = DateTime.now().difference(lastDate).inDays;

    if (difference <= 120) {
      await showPopupBlockedUpdate(lastDate);
      return true;
    }

    return false;
  }

  Future<DateTime?> getLastTicketDateByType(String type) async {
    try {
      final Response resFinished = await ticketsRepo.getTicketsUser(
        StatusTicketEnum.CONCLUIDO,
      );

      final Response resOpen = await ticketsRepo.getTicketsUser(
        StatusTicketEnum.ABERTO,
      );

      final List allTickets = [];

      if (resFinished.statusCode == 200 &&
          resFinished.body['content'] is List) {
        allTickets.addAll(resFinished.body['content']);
      }

      if (resOpen.statusCode == 200 && resOpen.body['content'] is List) {
        allTickets.addAll(resOpen.body['content']);
      }

      if (allTickets.isEmpty) return null;

      final tickets = allTickets
          .map((e) => TicketModel.fromJson(e))
          .where((t) => t.type == type)
          .toList();

      if (tickets.isEmpty) return null;

      tickets.sort(
        (a, b) => DateTime.parse(b.date).compareTo(DateTime.parse(a.date)),
      );

      return DateTime.parse(tickets.first.date);
    } catch (_) {
      return null;
    }
  }

  Future<void> showPopupBlockedUpdate(DateTime lastDate) async {
    final formattedDate =
        "${lastDate.day.toString().padLeft(2, '0')}/"
        "${lastDate.month.toString().padLeft(2, '0')}/"
        "${lastDate.year}";

    await PopupAppComponent.show(
      Get.context!,
      titleText: 'Aguarde o novo período de atualização',
      contentText:
          """
Você já solicitou uma atualização em $formattedDate.

A atualização cadastral só pode ser realizada após 120 dias da última solicitação.
""",
      titleButton: 'Estou ciente',
      onPressedConfirm: () {},
    );
  }

  Future<void> searchCep(BuildContext context) async {
    final String cep = editTextCepCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (cep.length == 8) {
      FocusScope.of(context).unfocus();
      final res = await repo.getDataCEP(cep);
      if (res.statusCode == 200 && res.body != null) {
        final BrasilCepModel data = BrasilCepModel.fromJson(res.body);
        apiCepData.value = data;
        editTextRoadCtrl.text = data.logradouro;
        editTextDistrictCtrl.text = data.bairro;
        editTextStateCtrl.text = data.estado;
        editTextCityCtrl.text = data.localidade;
      }
    }
  }

  Future<void> validFormAddress({required BuildContext context}) async {
    if (_areAddressFieldsFilled()) {
      await saveData(context: context, typeUpdate: TypeTicketEnum.ENDERECO);
    } else {
      await SnackbarAppComponent.show(
        context,
        text:
            'Preencha todos os campos e adicione o comprovante de residência antes de solicitar.',
      );
    }
  }

  Future<void> validFormContact({required BuildContext context}) async {
    if (editTextPhoneCtrl.text.isNotEmpty) {
      await saveData(context: context, typeUpdate: TypeTicketEnum.TELEFONE);
    } else {
      await SnackbarAppComponent.show(
        Get.context!,
        text: 'Preencha todos os campos antes de continuar.',
      );
    }
  }

  Future<void> saveData({
    required BuildContext context,
    required String typeUpdate,
  }) async {
    final oldContact = _buildOldContact();
    final oldAddress = _buildOldAddress();

    late final DataModel newContact;
    late final AddressModel newAddress;

    switch (typeUpdate) {
      case TypeTicketEnum.TELEFONE:
        newContact = DataModel(
          photo: oldContact.photo,
          phone: editTextPhoneCtrl.text,
          email: oldContact.email,
        );
        newAddress = oldAddress;
        break;

      case TypeTicketEnum.FOTO:
        newContact = DataModel(
          photo: photoBase64.value,
          phone: oldContact.phone,
          email: oldContact.email,
        );
        newAddress = oldAddress;
        break;

      case TypeTicketEnum.ENDERECO:
        final cepApi = apiCepData.value;
        if (cepApi == null) {
          await SnackbarAppComponent.show(context, text: 'Cep inválido.');
          return;
        }
        newContact = oldContact;
        newAddress = _buildNewAddressFromForm(cepApi);
        break;

      default:
        await SnackbarAppComponent.show(context, text: 'Tipo inválido.');
        return;
    }

    await _sendTicket(
      context: context,
      type: typeUpdate,
      oldContact: oldContact,
      newContact: newContact,
      oldAddress: oldAddress,
      newAddress: newAddress,
    );
  }

  Future<void> _sendTicket({
    required BuildContext context,
    required String type,
    required DataModel oldContact,
    required DataModel newContact,
    required AddressModel oldAddress,
    required AddressModel newAddress,
  }) async {
    if (_sendingTicket) {
      await SnackbarAppComponent.show(context, text: 'Aguarde...');
      return;
    }

    _sendingTicket = true;
    isLoading.value = true;

    try {
      FocusManager.instance.primaryFocus?.unfocus();
      final data = getDataProfile().dataProfile.value!;

      final TicketModel ticket = TicketModel(
        name: data.nomeUsuario ?? '',
        userIdentify: data.matricula ?? '',
        sector: data.setorNome ?? '',
        userId: data.codUsuario ?? '',
        status: StatusTicketEnum.ABERTO,
        date: DateTime.now().toIso8601String(),
        doc: docBase64.value ?? '',
        type: type,
        oldContact: oldContact,
        newContact: newContact,
        oldAddress: oldAddress,
        newAddress: newAddress,
      );

      final res = await repo.postTicket(data: ticket);

      await AuthStatusCode.getStatus(
        res,
        (res) {
          ticketEvent.value = 'SUCESSO';
          toScreenSuccess(context: context);
          resetData();
        },
        (error) async {
          await SnackbarAppComponent.show(context, text: error);
        },
      );
    } finally {
      _sendingTicket = false;
      isLoading.value = false;
    }
  }

  DataModel _buildOldContact() {
    final data = getDataProfile().dataProfile.value!;
    return DataModel(
      photo: data.photo ?? '',
      phone: data.telefone ?? '',
      email: data.codUsuario ?? '',
    );
  }

  AddressModel _buildOldAddress() {
    final data = getDataProfile().dataProfile.value!;
    return AddressModel(
      state: data.estado ?? '',
      city: data.cidade ?? '',
      street: data.rua ?? '',
      number: data.numero ?? '',
      zipCode: data.cep ?? '',
      district: data.bairro ?? '',
      complement: data.complemento ?? '',
    );
  }

  AddressModel _buildNewAddressFromForm(BrasilCepModel via) {
    return AddressModel(
      state: editTextStateCtrl.text,
      city: editTextCityCtrl.text,
      street: editTextRoadCtrl.text,
      number: editTextNumberCtrl.text,
      zipCode: editTextCepCtrl.text,
      district: editTextDistrictCtrl.text,
      complement: editTextComplementCtrl.text,
    );
  }

  bool _areAddressFieldsFilled() {
    return editTextCepCtrl.text.isNotEmpty &&
        editTextStateCtrl.text.isNotEmpty &&
        editTextCityCtrl.text.isNotEmpty &&
        editTextRoadCtrl.text.isNotEmpty &&
        editTextDistrictCtrl.text.isNotEmpty &&
        editTextNumberCtrl.text.isNotEmpty &&
        previewDocFile.value != null;
  }

  bool validPhotoAddress() {
    return previewDocFile.value != null;
  }

  String getAddress(ProfileModel data) {
    return '${data.rua}, ${data.numero}, ${data.cep}, ${data.bairro ?? ''} - ${data.cidade}, ${data.estado}'
        .toString();
  }

  Future<void> getPhotoFromCamera() async {
    isLoading.value = true;
    final result = await processImageService.getPhotoFromCam();

    if (result != null) {
      previewPhotoFile.value = result.previewFile;
      photoBase64.value = result.base64;
      isLoading.value = false;
    } else {
      isLoading.value = false;
    }
  }

  Future<void> getPhotoFromGallery() async {
    isLoading.value = true;
    final result = await processImageService.getPhotoFromGallery();

    if (result != null) {
      previewPhotoFile.value = result.previewFile;
      photoBase64.value = result.base64;
      isLoading.value = false;
    } else {
      isLoading.value = false;
    }
  }

  Future<void> getPhotoFromScanner(XFile file) async {
    resetData();
    isLoading.value = true;
    final result = await processImageService.cropperPhoto(file);

    if (result != null) {
      previewPhotoFile.value = File(file.path);
      photoBase64.value = result;
      isLoading.value = false;
    } else {
      isLoading.value = false;
    }
  }

  Future<void> getDocFromGallery() async {
    FocusManager.instance.primaryFocus?.unfocus();
    isLoading.value = true;
    final result = await processImageService.getPhotoFromGallery();

    if (result != null) {
      previewDocFile.value = result.previewFile;
      docBase64.value = result.base64;
      isLoading.value = false;
    } else {
      isLoading.value = false;
    }
  }

  void toScreenSuccess({required BuildContext context}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UpdateFinish(
          onPressedNext: () {
            if (isUpdateAllProfile) {
              Get.offAndToNamed(RoutesApp.ATUALIZACAO_CADASTRAL);
            } else {
              Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
            }
          },
        ),
      ),
    );
  }

  setIsUpdateAllProfile(bool value) {
    isUpdateAllProfile = value;
  }

  saveUpdateProgress() async {
    SharedPreferences sp = await SharedPreferences.getInstance();

    final now = DateTime.now();

    final key = '$UPDATE_PROFILE_PERIOD${now.year}';
    final alreadyOpened = sp.getBool(key) ?? false;

    if (!alreadyOpened) {
      await sp.setBool(key, true);
    }
  }

  void resetData() {
    editTextCepCtrl.clear();
    editTextRoadCtrl.clear();
    editTextDistrictCtrl.clear();
    editTextNumberCtrl.clear();
    editTextPhoneCtrl.clear();
    editTextStateCtrl.clear();
    editTextCityCtrl.clear();
    editTextComplementCtrl.clear();
    apiCepData.value = null;
    _sendingTicket = false;
    previewPhotoFile.value = null;
    previewDocFile.value = null;
    photoBase64.value = null;
    docBase64.value = null;
    apiCepData.value = null;
    loadContent.value = false;
    isLoading.value = false;
  }
}
