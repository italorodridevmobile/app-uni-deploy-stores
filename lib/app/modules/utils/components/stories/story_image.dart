import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_loader_flutter/image_loader_flutter.dart';

import '../../extensions/convert.extencion.dart';

/// Conteúdo de um Story do tipo "image". [source] aceita tanto uma URL
/// http(s) (ex.: notícias, cujo `smallPhotoUrl` já vem prefixado) quanto
/// uma imagem em base64 — o mesmo formato que `MediaModel.bg` usa nos
/// cards de filme/música/post da biblioteca (ver `card_movie.dart`,
/// `card_music.dart`, `card_project.dart`). Decide sozinho qual caminho
/// seguir a partir do conteúdo de [source].
class StoryImage extends StatefulWidget {
  final String? source;

  const StoryImage({super.key, this.source});

  @override
  State<StoryImage> createState() => _StoryImageState();
}

class _StoryImageState extends State<StoryImage> {
  bool _hasError = false;
  Future<File?>? _base64File;

  @override
  void initState() {
    super.initState();
    _prepareBase64();
  }

  @override
  void didUpdateWidget(covariant StoryImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source != widget.source) {
      _hasError = false;
      _prepareBase64();
    }
  }

  void _prepareBase64() {
    final value = widget.source?.trim() ?? '';
    if (value.isEmpty || value.startsWith('http')) {
      _base64File = null;
      return;
    }
    // Nome de arquivo determinístico (hash do conteúdo): evita que duas
    // imagens decodificadas quase ao mesmo tempo (comum numa fileira de
    // Stories) colidam no mesmo nome baseado em timestamp.
    _base64File = ConvertData.base64ToFile(value, 'story_${value.hashCode}.jpg');
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.source?.trim() ?? '';

    if (value.isEmpty || _hasError) {
      return _placeholder();
    }

    if (value.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: value,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        filterQuality: FilterQuality.medium,
        placeholder: (context, url) => _loading(),
        errorWidget: (context, url, error) => _placeholder(),
      );
    }

    return FutureBuilder<File?>(
      future: _base64File,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _loading();
        }
        final file = snapshot.data;
        if (snapshot.hasError || file == null) {
          return _placeholder();
        }
        return ImageLoaderFlutterWidgets(
          onTap: false,
          circle: false,
          radius: 0,
          image: file.path,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          bgColor: Colors.black,
          placeHolderWidget: const Icon(Icons.photo, color: Colors.white54),
        );
      },
    );
  }

  Widget _loading() {
    return const ColoredBox(
      color: Colors.black,
      child: Center(child: CircularProgressIndicator(color: Colors.white70)),
    );
  }

  Widget _placeholder() {
    return Container(
      color: Colors.black,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: Colors.white54,
        size: 48,
      ),
    );
  }
}
