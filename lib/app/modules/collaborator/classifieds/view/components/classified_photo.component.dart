import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';
import '../../controller/classifieds.controller.dart';

/// Foto de anúncio. As URLs da API exigem o token, então a imagem é baixada
/// em bytes pelo controller (com cache) em vez de usar `Image.network`.
class ClassifiedPhotoComponent extends StatelessWidget {
  final String? url;
  final BoxFit fit;
  final double iconSize;

  const ClassifiedPhotoComponent({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.iconSize = 32,
  });

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) return _placeholder();

    return FutureBuilder<Uint8List?>(
      future: Get.find<ClassifiedsController>().photoBytes(url!),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Container(
            color: AppColor.neutral4,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColor.pantone348C,
              ),
            ),
          );
        }
        final bytes = snapshot.data;
        if (bytes == null) return _placeholder();
        return Image.memory(bytes, fit: fit, gaplessPlayback: true);
      },
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColor.neutral4,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: AppColor.neutral2,
        size: iconSize,
      ),
    );
  }
}
