import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/collaborator/gallery_resumed.model.dart';
import '../../../../../data/models/collaborator/media.model.dart';
import '../../../../../data/models/collaborator/notice_resumed.model.dart';
import '../../../../../routers/app_routers.dart';
import '../../../../../services/config.service.dart';
import '../../../../../services/feed_notices.service.dart';
import '../../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../../utils/components/button_app.component.dart';
import '../../../../utils/components/carrousel_image_app.component.dart';
import '../../../../utils/components/progress_app.component.dart';
import '../../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/library.controller.dart';
import 'components/card_movie.dart';
import 'components/card_music.dart';
import 'components/card_notice.dart';

class LibraryPage extends GetView<LibraryController> {
  LibraryPage({super.key});

  ConfigService configService = Get.find<ConfigService>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return LoadingOverlay(
        color: Colors.transparent,
        isLoading: controller.isLoading.value,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            bottom: PreferredSize(
              preferredSize: Size(double.infinity, 0),
              child: ToolbarAppComponent(
                onPressedMenu: () {},
                title: "Biblioteca",
                showBackButton: true,
              ),
            ),
          ),
          body: SafeArea(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: () async {
                controller.loadData();
              },
              child: SingleChildScrollView(
                child: Obx(() {
                  return controller.isLoading.value == true
                      ? buildShimmer()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildGallery(),
                            buildSectionNotices(),
                            buildSectionMovies(),
                            buildSectionMusic(),
                            SizedBox(height: 30),
                          ],
                        );
                }),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget buildSectionNotices() {
    return Column(
      children: [
        labelSection(
          title: "Últimas notícias",
          subtitle: "Confira notícias mais recentes do portal intranet.",
        ),
        ValueListenableBuilder(
          valueListenable: controller.listNotices,
          builder: (context, List<NoticeResumedModel> list, child) {
            if (list.isNotEmpty) {
              return Column(
                children: [
                  SizedBox(
                    height: 265,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        NoticeResumedModel data = list[index];
                        return Row(
                          children: [
                            SizedBox(width: index > 0 ? 10 : 30),
                            CardNotice(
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
                            if (index == (list.length - 1)) SizedBox(width: 30),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 23),
                  buttonViewAll(
                    onPressed: () {
                      Get.toNamed(RoutesApp.LISTA_NOTICIAS);
                    },
                  ),
                ],
              );
            } else {
              return InfoListClearAppComponent(
                message: 'Não temos novidades no momento.',
              );
            }
          },
        ),
        const SizedBox(height: 22),
      ],
    );
  }

  Widget buildSectionMovies() {
    return Column(
      children: [
        labelSection(
          title: "Vídeos e VideoCasts",
          subtitle:
              "Assista aos VídeoCasts dos nossos especialistas e muito mais.",
        ),
        ValueListenableBuilder(
          valueListenable: controller.listMovies,
          builder: (context, List<MediaModel> list, child) {
            if (list.isNotEmpty) {
              return Column(
                children: [
                  SizedBox(
                    height: 265,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        return Row(
                          children: [
                            SizedBox(width: index > 0 ? 10 : 30),
                            CardMovie(
                              data: list[index],
                              onPressed: (data) {
                                controller.toPlayer(context, data);
                              },
                            ),
                            if (index == (list.length - 1)) SizedBox(width: 30),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 23),
                  buttonViewAll(
                    onPressed: () {
                      Get.toNamed(RoutesApp.LISTA_VIDEOS);
                    },
                  ),
                ],
              );
            } else {
              return InfoListClearAppComponent(
                message: 'Indisponíveis no momento.',
              );
            }
          },
        ),
        const SizedBox(height: 22),
      ],
    );
  }

  Widget buildSectionMusic() {
    return Column(
      children: [
        labelSection(
          title: "PodCasts",
          subtitle:
              "Assista aos PodCasts dos nossos especialistas e muito mais.",
        ),
        ValueListenableBuilder(
          valueListenable: controller.listMusics,
          builder: (context, List<MediaModel> list, child) {
            if (list.isNotEmpty) {
              return Column(
                children: [
                  SizedBox(
                    height: 147,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        MediaModel data = list[index];
                        return Row(
                          children: [
                            SizedBox(width: index > 0 ? 10 : 30),
                            CardMusic(
                              data: list[index],
                              onPressed: () {
                                controller.toPlayer(context, data);
                              },
                            ),
                            if (index == (list.length - 1)) SizedBox(width: 30),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 23),
                  buttonViewAll(
                    onPressed: () {
                      Get.toNamed(RoutesApp.LISTA_MUSICAS);
                    },
                  ),
                ],
              );
            } else {
              return InfoListClearAppComponent(
                message: 'Indisponíveis no momento.',
              );
            }
          },
        ),
      ],
    );
  }

  Widget buildSectionHighlightsOfTheMonth() {
    return Column(
      children: [
        labelSection(
          title: "Destaques do mês",
          subtitle: "Conheça quem fez a diferença neste mês.",
        ),
        ValueListenableBuilder(
          valueListenable: controller.listHighlightsOfTheMonth,
          builder: (context, List<MediaModel> list, child) {
            if (list.isNotEmpty) {
              return SizedBox(
                height: 265,
                child: CarrouselImageAppComponent(
                  imageUrls: list.map((el) => el.bg).toList(),
                  titles: list.map((el) => el.title.toString()).toList(),
                  descriptions: list.map((el) => "Ver detalhes").toList(),
                  onClick: (index) {
                    // showDetailPostModal(context, list[index]);
                  },
                ),
              );
            } else {
              return InfoListClearAppComponent(
                message: 'Não temos novidades no momento.',
              );
            }
          },
        ),
        const SizedBox(height: 22),
      ],
    );
  }

  Widget buildGallery() {
    return Column(
      children: [
        labelSection(
          title: "Destaques da semana",
          subtitle: "Confira os destaques do portal intranet.",
        ),
        ValueListenableBuilder(
          valueListenable: controller.listGalleryPhotos,
          builder: (context, List<GalleryResumedModel> list, child) {
            if (list.isNotEmpty) {
              return Column(
                children: [
                  SizedBox(
                    height: 265,
                    child: CarrouselImageAppComponent(
                      pageController: controller.pageController,
                      imageUrls: list
                          .map(
                            (el) =>
                                "https://intranet.unimedjp.com.br/arquivos/galeria/${el.smallPhotoUrl}",
                          )
                          .toList(),
                      titles: list.map((el) => el.title.toString()).toList(),
                      descriptions: list
                          .map((el) => el.titleCategory ?? "")
                          .toList(),
                      onClick: (index) {
                        Get.toNamed(
                          RoutesApp.DETALHES_GALERIAS,
                          arguments: {"idGallery": list[index].id},
                        );
                        Get.find<FeedNoticeService>().addPointsWatchNotices(
                          id: list[index].id,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 23),
                  buttonViewAll(
                    onPressed: () {
                      Get.toNamed(RoutesApp.LISTA_GALERIAS);
                    },
                  ),
                ],
              );
            } else {
              return InfoListClearAppComponent(
                message: 'Não temos novidades no momento.',
              );
            }
          },
        ),
        const SizedBox(height: 22),
      ],
    );
  }

  Widget labelSection({required String title, required String subtitle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontFamily: AppFont.UnimedSlab,
              color: AppColor.highlight9,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontFamily: AppFont.UnimedSans,
              color: AppColor.pantone7722C,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 22),
        ],
      ),
    );
  }

  Widget buttonViewAll({required onPressed}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ValueListenableBuilder(
                    valueListenable: controller.listMovies,
                    builder: (context, List<MediaModel> list, child) {
                      if (list.isNotEmpty) {
                        return ButtonAppComponent(
                          padding: const EdgeInsets.all(0),
                          label: "Ver mais",
                          onPressed: () {
                            onPressed();
                          },
                        );
                      } else {
                        return Container();
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildShimmer() {
    return Column(
      children: [
        for (var i = 0; i < 5; i++)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsetsGeometry.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: 5,
                ),
                child: Shimmer(
                  duration: Duration(minutes: 10),
                  interval: Duration(minutes: 10),
                  colorOpacity: 0,
                  enabled: true,
                  direction: ShimmerDirection.fromLTRB(),
                  child: Container(
                    height: 30,
                    width: 150,
                    padding: const EdgeInsets.all(44),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: AppColor.info[100]?.withAlpha(77),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsGeometry.only(
                  left: 20,
                  right: 20,
                  top: 5,
                  bottom: 5,
                ),
                child: Shimmer(
                  duration: Duration(seconds: 5),
                  interval: Duration(seconds: 5),
                  colorOpacity: 0,
                  enabled: true,
                  direction: ShimmerDirection.fromLTRB(),
                  child: Container(
                    height: 30,
                    padding: const EdgeInsets.all(44),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: AppColor.info[100]?.withAlpha(77),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsGeometry.only(left: 20, right: 20),
                child: Shimmer(
                  duration: Duration(seconds: 5),
                  interval: Duration(seconds: 5),
                  colorOpacity: 0,
                  enabled: true,
                  direction: ShimmerDirection.fromLTRB(),
                  child: Container(
                    height: 200,
                    padding: const EdgeInsets.all(44),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: AppColor.info[100]?.withAlpha(77),
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
