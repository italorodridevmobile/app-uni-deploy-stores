import 'dart:convert';

import 'package:app_colabora_unimedjp/app/data/repository/collaborator/exams.repository.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/exams/enums/enum_status_exam.enum.dart';
import 'package:app_colabora_unimedjp/app/services/authentication.service.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../data/models/collaborator/exam.model.dart';
import '../data/models/collaborator/profile.model.dart';
import '../data/repository/collaborator/onesignal.repository.dart';
import '../data/repository/collaborator/profile.repository.dart';
import '../data/utils/statuscode_validator.dart';
import '../routers/app_routers.dart';
import 'notifications.service.dart';

class ProfileService extends GetxService {
  final AuthenticationService authenticationService =
      Get.find<AuthenticationService>();
  ProfileRepository profileRepo = ProfileRepository();
  ExamsRepository examsRepo = ExamsRepository();
  OneSignalRepository oneSignalRepository = OneSignalRepository();
  ValueNotifier<ProfileModel?> dataProfile = ValueNotifier<ProfileModel?>(null);
  ValueNotifier<ProfileModel?> dataProfileCoop = ValueNotifier<ProfileModel?>(null);
  RxBool showGreeting = false.obs;
  bool get isAppleUser =>
      authenticationService.userSession.value != null &&
      authenticationService.userSession.value!.userId == 'apple.app';

  Future<ProfileService> init() async {
    return this;
  }

  Future<Response> loadDataProfile() async {
    if (authenticationService.userSession.value != null) {
      if (authenticationService.userSession.value!.userId == 'apple.app') {
        dataProfile.value = ProfileModel(
          id: -1,
          codUsuario: 'apple.app',
          nomeUsuario: "Usuário Apple",
          nomeCompleto: "Usuário Apple",
          cargo: "Testador",
          setorNome: "Apple",
          telefone: "8399999999",
          matricula: "23334",
          cep: "59700000",
          estado: "California",
          cidade: "Vale do Silicio",
          rua: "Rua da Apple",
          complemento: "",
          numero: "999",
        );

        return Response(statusCode: 200, body: dataProfile.value);
      }
    }

    Response res = await profileRepo.getProfile();

    await AuthStatusCode.getStatus(res, (message) async {
      if (res.body != null) {
        ProfileModel data = ProfileModel.fromJson(res.body[0]);
        data.photo = await loadProfilePhoto();
        dataProfile.value = data;

        searchExams();
        subscribeUserPush(data: data);
      }
    }, (error) async {});

    return res;
  }

  Future<String?> loadProfilePhoto() async {
    final bytes = await profileRepo.getProfilePhoto();
    if (bytes == null || bytes.isEmpty) return null;
    return base64Encode(bytes);
  }

  Future<Response> loadDataProfileCoop() async {
    Response res = await profileRepo.getProfileCoop();

    await AuthStatusCode.getStatus(res, (message) {
      if (res.body != null) {
        dataProfileCoop.value = ProfileModel.fromJsonCoop(res.body);
      }
    }, (error) async {});

    return res;
  }

  subscribeUserPush({required ProfileModel data}) async {
    Response res = await oneSignalRepository.postSubscribeOneSignal(
      externalId: data.codUsuario.toString(),
      phoneNumber: '+55${data.telefone}',
      email: '${data.codUsuario}@unimedjp.com.br',
      pushToken: data.codUsuario.toString(),
    );

    await AuthStatusCode.getStatus(res, (message) {}, (error) {
      Exception(error);
    });
  }

  Future searchExams() async {
    Response res = await examsRepo.getExams();
    await AuthStatusCode.getStatus(res, (message) async {
      if (res.body != null) {
        List<ExamModel> list = [];
        for (var i in res.body) {
          ExamModel data = ExamModel.fromJson(i);
          list.add(data);
        }
        validNotificationExams(list);
      }
    }, (error) {});
  }

  Future validNotificationExams(List<ExamModel> exams) async {
    for (var i in exams) {
      if (i.statusVencimento == StatusExamEnum.VENCIDO) {
        await NotificationService.showNotification(
          title: 'Seu exame ${i.tipoExame} está vencido.',
          body: 'Entrar em contato com a Medicina Ocupacional, ramal 8629.',
          payload: RoutesApp.EXAMES,
        );
      } else if (i.statusVencimento == StatusExamEnum.ATENCAO) {
        await NotificationService.showNotification(
          title: 'Seu exame ${i.tipoExame} está próximo.',
          body: 'Entrar em contato com a Medicina Ocupacional, ramal 8629.',
          payload: RoutesApp.EXAMES,
        );
      }
    }
  }
}
