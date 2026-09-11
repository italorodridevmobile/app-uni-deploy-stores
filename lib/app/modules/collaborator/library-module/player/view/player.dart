import 'dart:io';

import 'package:app_colabora_unimedjp/app/modules/utils/components/text_app.component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/button.component.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:image_loader_flutter/image_loader_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/collaborator/media.model.dart';
import '../../../../../services/player.services.dart';
import '../../../../utils/components/alerts/popup_double_app.component.dart';
import '../../../../utils/components/toolbars/toolbar_app.component.dart';
import '../../../../utils/extensions/convert.extencion.dart';
import '../../library/enums/type_midia_enum.dart';
import 'components/iframe_yt.dart';

const blackDegrade = Color.fromARGB(225, 0, 0, 0);

class PlayerPage extends StatefulWidget {
  MediaModel data;

  PlayerPage({super.key, required this.data});

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  final PlayerService playerService = Get.find<PlayerService>();
  bool isLiked = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          playerService.backAndStop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: ValueListenableBuilder(
            valueListenable: playerService.currentMedia,
            builder: (context, dataMedia, child) {
              if (dataMedia != null) {
                return Stack(
                  children: [
                    FutureBuilder(
                      future: loadImage(dataMedia.bg.toString()),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (snapshot.hasError) {
                          return Icon(Icons.image, size: 50);
                        }
                        return ImageLoaderFlutterWidgets(
                          onTap: false,
                          circle: false,
                          radius: 0,
                          image: snapshot.data!.path,
                          fit: BoxFit.cover,
                          height: double.infinity,
                          width: double.infinity,
                          bgColor: Colors.black,
                        );
                      },
                    ),

                    Container(
                      height: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [blackDegrade, Colors.transparent],
                          stops: [0.0, 1.0],
                        ),
                      ),
                    ),
                    Container(
                      height: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [blackDegrade, Colors.transparent],
                          stops: [0.0, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      left: 0,
                      child: Column(
                        children: [
                          ToolbarAppComponent(
                            colorText: Colors.white,
                            colorIcon: Colors.white,
                            onPressedMenu: () {},
                            title: dataMedia.type == TypeLibraryEnum.movie
                                ? (dataMedia.isLive == true
                                      ? 'Live ao vivo'
                                      : dataMedia.category.toString())
                                : dataMedia.category.toString(),
                          ),
                          toolbar(dataMedia),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 0,
                      bottom: 0,
                      right: 0,
                      left: 0,
                      child: ValueListenableBuilder(
                        valueListenable: playerService.isPlaying,
                        builder: (context, value, child) {
                          if (value == false) {
                            return controllersPlayer(dataMedia);
                          } else {
                            return Obx(() {
                              bool repeat = playerService.repeat.value;
                              return IframeYT(
                                idUrl: convertUrl(
                                  dataMedia.url.toString(),
                                ).toString(),
                                mute: false,
                                autoPlay: true,
                                isLive: dataMedia.isLive!,
                                forceHD: false,
                                enableCaption: false,
                                loop: repeat,
                                onMetaData: (data) {
                                  if (data is YoutubeMetaData) {
                                    playerService.currentMetaData.value = data;
                                  }
                                },
                                onReady: () {},
                                onEnded: () {
                                  playerService.addPointsWatchMovie(
                                    dataMedia: dataMedia,
                                  );
                                  playerService.stop();
                                  playerService.setPortrait();
                                },
                                onPause: () {
                                  playerService.playPause();
                                  playerService.setPortrait();
                                },
                                onEnterFullScreen: () {},
                                onPlaying: () {},
                              );
                            });
                          }
                        },
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      left: 0,
                      child: Padding(
                        padding: EdgeInsetsGeometry.all(20),
                        child: ValueListenableBuilder(
                          valueListenable: playerService.isPlaying,
                          builder: (context, value, child) {
                            if (value == true) {
                              return Container();
                            } else {
                              return Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: SizedBox(
                                          height: 60,
                                          child: controllersBottom(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                );
              } else {
                return Center(
                  child: Padding(
                    padding: EdgeInsetsGeometry.all(30),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextAppComponent(
                          value:
                              'Conteúdo indisponível no momento, tente mais tarde.',
                          textAlign: TextAlign.center,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColor.pantone7722C,
                        ),
                        SizedBox(height: 10),
                        ButtonStylizedComponent(
                          label: TextAppComponent(
                            value: 'Voltar ao menu',
                            fontSize: 14,
                          ),
                          borderRadius: 16,
                          padding: EdgeInsetsGeometry.symmetric(
                            vertical: 10,
                            horizontal: 10,
                          ),
                          onPressed: () {
                            Get.back();
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }

  Widget toolbar(MediaModel data) {
    return Padding(
      padding: EdgeInsets.only(top: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 300,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextAppComponent(
                  value: data.title.toString(),
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                  textAlign: TextAlign.center,
                  fontFamily: AppFont.UnimedSlab,
                ),
                TextAppComponent(
                  value: data.isLive == true
                      ? 'Ao vivo'
                      : '${data.time.toString()} min',
                  color: AppColor.pantone382C,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  textAlign: TextAlign.center,
                  fontFamily: AppFont.UnimedSans,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget controllersPlayer(MediaModel data) {
    return Padding(
      padding: EdgeInsetsGeometry.all(30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {
              playerService.prev(type: data.type.toString());
            },
            icon: SvgPicture.asset('assets/svg/arrow_back_player.svg'),
          ),
          IconButton(
            onPressed: () async {
              await showAlertOpenYoutube(
                context,
                youtubeUrl: data.url.toString(),
                onWatchInApp: () {
                  playerService.playPause();
                },
              );
            },
            icon: SvgPicture.asset('assets/svg/play_player.svg'),
          ),
          IconButton(
            onPressed: () {
              playerService.next(type: data.type.toString());
            },
            icon: SvgPicture.asset('assets/svg/arrow_forward_player.svg'),
          ),
        ],
      ),
    );
  }

  Widget controllersBottom() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  Get.back();
                },
                icon: SvgPicture.asset('assets/svg/menu_player.svg'),
              ),
              Obx(() {
                bool aleatory = playerService.aleatory.value;
                return IconButton(
                  onPressed: () {
                    playerService.aleatory.value =
                        !playerService.aleatory.value;
                    setState(() {});
                  },
                  icon: SvgPicture.asset(
                    'assets/svg/aleatory_player.svg',
                    colorFilter: ColorFilter.mode(
                      aleatory ? AppColor.pantone382C : Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        Container(),
        SizedBox(
          child: Row(
            children: [
              Obx(() {
                final repeat = playerService.repeat;
                return IconButton(
                  onPressed: () {
                    playerService.repeat.value = !playerService.repeat.value;
                  },
                  icon: SvgPicture.asset(
                    'assets/svg/repeat_player.svg',
                    colorFilter: ColorFilter.mode(
                      repeat.value ? AppColor.pantone382C : Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  String? convertUrl(String url) {
    try {
      final uri = Uri.parse(url.trim());

      // Caso 1: youtube.com/watch?v=xxxx
      if (uri.host.contains('youtube.com')) {
        return uri.queryParameters['v'];
      }

      if (uri.host.contains('youtu.be')) {
        return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(1, '0');

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours > 0) {
      return "${twoDigits(hours)}:${twoDigits(minutes)} hrs";
    } else {
      return "${twoDigits(minutes)} min";
    }
  }

  Future<File?> loadImage(String fileBase64) async {
    final file = await ConvertData.base64ToFile(
      fileBase64,
      '${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    return file;
  }

  Future<void> showAlertOpenYoutube(
    BuildContext context, {
    required String youtubeUrl,
    required VoidCallback onWatchInApp,
  }) async {
    await PopupDoubleAppComponent.show(
      context,
      imageUrl: '',
      titleText: 'Deseja assistir no YouTube?',
      contentText:
          'Você pode ver no YouTube ou no app, escolha a melhor opção para você.',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.neutral1,
      fontSizeTitle: 18,
      titleButton1: 'Assistir no YouTube',
      textColorBtn1: AppColor.pantone348C,
      borderColorBtn1: AppColor.pantone348C,
      backgroundColorBtn1: Colors.transparent,
      onPressedBtn1: () async {
        final videoId = convertUrl(youtubeUrl);
        if (videoId != null) {
          final fullUrl = 'https://www.youtube.com/watch?v=$videoId';
          if (await canLaunchUrl(Uri.parse(fullUrl))) {
            await launchUrl(
              Uri.parse(fullUrl),
              mode: LaunchMode.externalApplication,
            );
          }
        }
      },
      titleButton2: 'Assistir no app',
      textColorBtn2: Colors.white,
      backgroundColorBtn2: AppColor.pantone348C,
      borderColorBtn2: AppColor.pantone348C,
      onPressedBtn2: onWatchInApp,
    );
  }
}
