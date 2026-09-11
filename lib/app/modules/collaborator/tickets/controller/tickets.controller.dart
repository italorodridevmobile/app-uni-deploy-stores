import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../../data/models/auth/ticket.model.dart';
import '../../../../data/repository/collaborator/tickets.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../../services/authentication.service.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../../update-profile/enums/status_ticket.enum.dart';
class TicketsController extends GetxController {
  TicketsRepository repo = TicketsRepository();
  ValueNotifier<List<TicketModel>> listTickets = ValueNotifier([]);
  String currentStatus = StatusTicketEnum.ABERTO;


  @override
  void onReady() {
    getTickets();
    super.onReady();
  }

  AuthenticationService getUser() {
    return Get.find<AuthenticationService>();
  }

  getTickets() async {
    listTickets.value = [];
    Response res = await repo.getTicketsUser(currentStatus);
    await AuthStatusCode.getStatus(
      res,
      (success) {
        List<TicketModel> list = [];
        if (res.body != null) {
          for (var i in res.body['content']) {
            TicketModel data = TicketModel.fromJson(i);
            list.add(data);
          }
          listTickets.value = list;
          listTickets.value.sort((a, b) => b.date.compareTo(a.date));
        }
      },
      (error) async {
        await SnackbarAppComponent.show(Get.context!, text: error);
      },
    );
  }
}
