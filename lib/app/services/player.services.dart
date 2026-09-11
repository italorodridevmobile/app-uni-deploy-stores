import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../data/models/collaborator/media.model.dart';
import '../data/repository/collaborator/library.repository.dart';
import '../modules/collaborator/library-module/library/enums/type_midia_enum.dart';
import '../modules/utils/components/alerts/popup_app.component.dart';

class PlayerService extends GetxService {
  LibraryRepository libraryRepo = LibraryRepository();
  ValueNotifier<bool> isPlaying = ValueNotifier(false);
  ValueNotifier<YoutubeMetaData?> currentMetaData =
      ValueNotifier<YoutubeMetaData?>(null);
  ValueNotifier<MediaModel?> currentMedia = ValueNotifier<MediaModel?>(null);

  ValueNotifier<List<MediaModel>> playListMusic =
      ValueNotifier<List<MediaModel>>([]);
  ValueNotifier<List<MediaModel>> playListMovies =
      ValueNotifier<List<MediaModel>>([]);

  List<MediaModel> _originalMusic = [];
  List<MediaModel> _originalMovies = [];

  RxBool repeat = false.obs;
  RxBool aleatory = false.obs;

  Future<PlayerService> init() async {
    ever(repeat, (bool value) {
      if (value) {
        _shufflePlaylists();
      } else {
        _restorePlaylists();
      }
    });
    return this;
  }

  void playPause() => isPlaying.value = !isPlaying.value;

  void stop() => isPlaying.value = false;

  void backAndStop() {
    if (isPlaying.value) {
      isPlaying.value = false;
    } else {
      Get.back();
    }
  }

  void prev({required String type}) {
    if (currentMedia.value == null) return;
    final playlist = _getPlaylist(type);
    final index = playlist.indexOf(currentMedia.value!);

    if (index > 0) {
      currentMedia.value = playlist[index - 1];
    }
  }

  void next({required String type}) {
    if (currentMedia.value == null) return;
    final playlist = _getPlaylist(type);
    final index = playlist.indexOf(currentMedia.value!);

    if (index + 1 < playlist.length) {
      currentMedia.value = playlist[index + 1];
    }
  }

  List<MediaModel> _getPlaylist(String type) {
    switch (type) {
      case TypeLibraryEnum.movie:
        return playListMovies.value;
      case TypeLibraryEnum.music:
        return playListMusic.value;
      default:
        return [];
    }
  }

  Future<void> addPointsWatchMovie({required MediaModel dataMedia}) async {
    Response res = await libraryRepo.postWatchMedia(id: dataMedia.id!);
    if (res.statusCode == 204) {
      await PopupAppComponent.show(
        Get.context!,
        titleText: 'Você acaba de ganhar 10 pontos!',
        contentText:
            'Continue acompanhando as novidades da Unimed JP e fique por dentro das nossas iniciativas. A sua participação faz a diferença!',
        titleButton: 'Continuar',
        onPressedConfirm: () {},
      );
    } else if (res.statusCode == 409) {
      print('Você já recebeu pontos por acessar esse conteúdo.');
    }
  }

  void _shufflePlaylists() {
    _originalMusic = List.from(playListMusic.value);
    _originalMovies = List.from(playListMovies.value);

    playListMusic.value = List.from(playListMusic.value)..shuffle();
    playListMovies.value = List.from(playListMovies.value)..shuffle();
  }

  void _restorePlaylists() {
    playListMusic.value = List.from(_originalMusic);
    playListMovies.value = List.from(_originalMovies);
  }

  void setPortrait() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  void setLandscape() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
  }
}
