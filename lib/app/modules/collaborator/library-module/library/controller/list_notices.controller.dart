import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../../data/models/collaborator/notice_resumed.model.dart';
import '../../../../../data/repository/collaborator/notice_repository.dart';
import '../../../../../data/utils/statuscode_validator.dart';
import '../../../../../services/config.service.dart';

class ListNoticesController extends GetxController {

  final ConfigService configService = Get.find<ConfigService>();
  NoticeRepository noticeRepository = NoticeRepository();
  ScrollController scrollController = ScrollController();

  RxInt currentPage = 0.obs;
  int totalPages = 0;
  RxBool firstLoad = (false).obs;
  RxList<NoticeResumedModel> listNotices = <NoticeResumedModel>[].obs;

  @override
  void onReady() {
    detectEndReachInScroll();
    loadNextNotices();
    super.onReady();
  }

  detectEndReachInScroll() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent &&
          !scrollController.position.outOfRange) {
        if (!configService.isLoading && currentPage.value < totalPages) {
          loadNextNotices();
        }
      }
    });
  }

  loadNextNotices() async {

    try {
      final res = await noticeRepository.getNotice(currentPage.value);

      AuthStatusCode.getStatus(
        res, 
        (message) {

          final list = (res.body['content'] as List)
                .map((i) => NoticeResumedModel.fromMap(i))
                .toList();

          listNotices.addAll(list);
          listNotices.refresh();
          totalPages = res.body['totalPages'];

          currentPage.value = currentPage.value + 1;
        },
        (error) {
        } 
      );
    } catch (e) {

    } finally {
      firstLoad.value = true;
    }
  }
  
}