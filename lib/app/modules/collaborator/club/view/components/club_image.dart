import 'package:flutter/material.dart';
import 'package:image_loader_flutter/image_loader_flutter.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../data/models/collaborator/item_club.model.dart';

/// Imagem de uma empresa do clube. O backend devolve em `bg` tanto URLs http(s)
/// quanto data URI base64 (mesma entrada que o detalhe usa), então `bg` é
/// repassado direto ao [ImageLoaderFlutterWidgets]; `bg_url` é só fallback.
class ClubImage extends StatelessWidget {
  final EnterpriseClubModel data;
  final double size;

  const ClubImage({super.key, required this.data, this.size = 80});

  @override
  Widget build(BuildContext context) {
    final bg = data.bg?.trim() ?? '';
    final bgUrl = data.bg_url?.trim() ?? '';
    final image = bg.isNotEmpty ? bg : bgUrl;

    if (image.isEmpty) {
      return Container(
        width: size,
        height: size,
        color: AppColor.pantone348C.withAlpha(30),
        child: Icon(Icons.storefront, color: AppColor.pantone348C),
      );
    }

    return ImageLoaderFlutterWidgets(
      onTap: false,
      circle: false,
      radius: 100,
      image: image,
      width: size,
      height: size,
      fit: BoxFit.cover,
      borderColor: AppColor.pantone348C,
      bgColor: Colors.white,
      placeHolderWidget: const Icon(Icons.photo, color: Colors.white),
    );
  }
}
