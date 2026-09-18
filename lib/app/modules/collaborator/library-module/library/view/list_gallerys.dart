import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../routers/app_routers.dart';
import '../../../../../services/feed_notices.service.dart';
import '../../../../utils/components/progress_app.component.dart';
import '../../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/list_gallerys.controller.dart';
import 'components/card_gallery_total.dart';

class ListGallerysPage extends GetView<ListGallerysController> {
  ListGallerysPage({super.key});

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
            title: "Galeria de Fotos",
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

                    if (controller.listGallery.isNotEmpty) {
                      return ListView.builder(
                        controller: controller.scrollController,
                        itemCount: controller.listGallery.length + 1,
                        itemBuilder: (context, index) {
                          if (index == controller.listGallery.length) {
                            return Container(child: ProgressAppComponent());
                          }

                          final data = controller.listGallery[index];
                          return Column(
                            children: [
                              CardGalleryTotal(
                                data: data,
                                onPressed: () {
                                  Get.toNamed(
                                    RoutesApp.DETALHES_GALERIAS,
                                    arguments: {"idGallery": data.id},
                                  );
                                  Get.find<FeedNoticeService>()
                                      .addPointsWatchGallery(id: data.id);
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
