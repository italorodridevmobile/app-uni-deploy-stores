import 'dart:io';
import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../config/colors/colors.dart';
import '../../../../../../config/fonts/fonts.dart';
import '../../../../../../data/models/collaborator/notice_resumed.model.dart';
import '../../../../../utils/extensions/convert.extencion.dart';
import '../../../../../utils/extensions/date_time_extensions.dart';

class CardNotice extends StatelessWidget {
  CardNotice({super.key, required this.data});

  final double PROPORTION_CARD_VIDEO = 0.409669211;

  final NoticeResumedModel data;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Get.toNamed(
          RoutesApp.DETALHES_NOTICIA,
          arguments: {
            "idNotice": data.id
          }
        );
      },
      child: Container(
        height: 265,
        width: Get.width - 50,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
        child: Stack(
          children: [
            // Fundo
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                color: AppColor.pantone7722C,
                child: CachedNetworkImage(
                  filterQuality: FilterQuality.medium,
                  imageUrl: "https://intranet.unimedjp.com.br/arquivos/fotos/${data.smallPhotoUrl}",
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  useOldImageOnUrlChange: true,
                  placeholder: (context, url) {
                    return const Center(
                      child: Icon(Icons.photo, color: Colors.white),
                    );
                  },
                  errorWidget: (context, error, stackTrace) {
                    return const Icon(Icons.image, size: 50);
                  },
                ),
              ),
            ),
            // Degradê
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withAlpha(60), Colors.black],
                  stops: [0.0, 1.0],
                ),
              ),
            ),

            // Informações embaixo
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (data.titleCategory != null) Text(
                    data.titleCategory!,
                    style: TextStyle(
                      fontFamily: AppFont.UnimedSlab,
                      fontWeight: FontWeight.w600,
                      color: AppColor.pantone382C,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    data.title.toString(),
                    style: TextStyle(
                      fontFamily: AppFont.UnimedSlab,
                      fontWeight: FontWeight.w600,
                      color: AppColor.background,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    DateTimeExtensions.formatDate(
                      data.datePublication.toString(),
                      'dd/MM/yyyy HH:mm',
                    ),
                    style: TextStyle(
                      fontFamily: AppFont.UnimedSlab,
                      fontWeight: FontWeight.w600,
                      color: AppColor.pantone382C,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  getStringDate() {
    final date = DateTimeExtensions.formatDate(
      data.datePublication.toString(),
      'dd/MM/yyyy HH:mm',
    );
    return date;
  }

  Future<File?> loadImage(String fileBase64) async {
    final file = await ConvertData.base64ToFile(
      fileBase64,
      '${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    return file;
  }
}
