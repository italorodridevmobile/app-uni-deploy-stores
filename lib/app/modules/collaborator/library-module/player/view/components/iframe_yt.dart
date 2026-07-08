import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../../../../config/colors/colors.dart';
import '../../../../../utils/components/progress_app.component.dart';

class IframeYT extends StatefulWidget {
  String idUrl;
  VoidCallback onReady;
  VoidCallback onPlaying;
  VoidCallback onPause;
  VoidCallback onEnded;
  VoidCallback onEnterFullScreen;
  Function onMetaData;
  bool mute;
  bool autoPlay;
  bool isLive;
  bool forceHD;
  bool enableCaption;
  bool loop;

  IframeYT({
    super.key,
    required this.idUrl,
    required this.onPlaying,
    required this.onReady,
    required this.onEnded,
    required this.onPause,
    required this.onEnterFullScreen,
    required this.onMetaData,
    required this.mute,
    required this.autoPlay,
    required this.isLive,
    required this.forceHD,
    required this.enableCaption,
    required this.loop,
  });

  @override
  State<IframeYT> createState() => _IframeYTState();
}

class _IframeYTState extends State<IframeYT> {
  late YoutubePlayerController _controller;
  RxBool isLoading = false.obs;

  @override
  void initState() {
    isLoading.value = true;
    _controller = YoutubePlayerController(
      initialVideoId: widget.idUrl,
      flags: YoutubePlayerFlags(
        mute: widget.mute,
        hideThumbnail: true,
        useHybridComposition: false,
        autoPlay: widget.autoPlay,
        isLive: widget.isLive,
        forceHD: widget.forceHD,
        enableCaption: widget.enableCaption,
        loop: widget.loop,
      ),
    )..addListener(listener);

    super.initState();
  }

  void listener() {
    /*

      /// Indica o estado quando o player não está carregado com nenhum vídeo.
      unknown,

      /// Indica o estado quando o player carrega o primeiro vídeo.
      unStarted,

      /// Indica o estado quando o player terminou de reproduzir um vídeo.
      ended,

      /// Indica o estado quando o player está reproduzindo vídeo.
      playing,

      /// Indica o estado quando o player está em pausa.
      paused,

      /// Indica o estado quando o player está armazenando dados (buffer) da internet.
      buffering,

      /// Indica o estado quando o player carrega o vídeo e está pronto para ser reproduzido.
      cued,


    */
    PlayerState playerState = _controller.value.playerState;
    isLoading.value = true;
    if (playerState == PlayerState.unknown) {
    } else if (playerState == PlayerState.playing) {
      widget.onPlaying();
      isLoading.value = false;
    } else if (playerState == PlayerState.paused) {
      widget.onPause();
    } else if (playerState == PlayerState.ended) {}
    final videoMetaData = _controller.metadata;
    widget.onMetaData(videoMetaData);
  }

  @override
  void deactivate() {
    _controller.pause();
    super.deactivate();
  }

  @override
  void dispose() {
    isLoading.value = false;
    _controller.pause();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return LoadingOverlay(
        color: Colors.black,
        isLoading: isLoading.value,
        progressIndicator: ProgressAppComponent(),
        child: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: YoutubePlayerBuilder(
            onExitFullScreen: () {
              widget.onEnterFullScreen();
              SystemChrome.setPreferredOrientations(DeviceOrientation.values);
            },
            onEnterFullScreen: () {},
            player: YoutubePlayer(
              controller: _controller,
              showVideoProgressIndicator: true,
              liveUIColor: AppColor.pantone382C,
              progressIndicatorColor: AppColor.pantone382C,
              thumbnail: Container(color: Colors.black),
              progressColors: ProgressBarColors(
                handleColor: AppColor.pantone382C,
                backgroundColor: Colors.white,
                playedColor: AppColor.pantone382C,
                bufferedColor: AppColor.pantone7722C,
              ),
              onReady: () {
                widget.onReady();
              },
              onEnded: (data) {
                widget.onEnded();
              },
            ),
            builder: (context, player) {
              return player;
            },
          ),
        ),
      );
    });
  }

  loadNextMovie({required YoutubeMetaData data}) {
    //_controller.load(widget.ids[widget.ids.indexOf(data.videoId) + 1 % widget.ids.length]);
  }
}
