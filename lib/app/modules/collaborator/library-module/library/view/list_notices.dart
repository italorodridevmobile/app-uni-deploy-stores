import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../routers/app_routers.dart';
import '../../../../../services/config.service.dart';
import '../../../../../services/feed_notices.service.dart';
import '../../../../utils/components/progress_app.component.dart';
import '../../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/list_notices.controller.dart';
import 'components/card_notice_total.dart';

class ListNoticesPage extends GetView<ListNoticesController> {
  ListNoticesPage({super.key});

  final ConfigService configService = Get.find<ConfigService>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            colorText: AppColor.pantone348C,
            onPressedMenu: () {},
            title: "Notícias",
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColor.primary,
          onRefresh: () async {},
          child: Column(
            children: [
              const SizedBox(height: 20),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Obx(() {
                    if (controller.firstLoad.value == false) {
                      return const Center(child: ProgressAppComponent());
                    }

                    if (controller.listNotices.isNotEmpty) {
                      return ListView.builder(
                        controller: controller.scrollController,
                        itemCount: controller.listNotices.length + 1,
                        itemBuilder: (context, index) {
                          if (index == controller.listNotices.length) {
                            return ProgressAppComponent();
                          }

                          final data = controller.listNotices[index];
                          return Column(
                            children: [
                              CardNoticeTotal(
                                data: data,
                                onPressed: () {
                                  Get.toNamed(
                                    RoutesApp.DETALHES_NOTICIA,
                                    arguments: {"idNotice": data.id},
                                  );
                                  Get.find<FeedNoticeService>()
                                      .addPointsWatchNotices(id: data.id);
                                },
                              ),
                              const SizedBox(height: 40),
                            ],
                          );
                        },
                      );
                    } else {
                      return const Center(
                        child: Text("Nenhuma notícia encontrada."),
                      );
                    }
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
