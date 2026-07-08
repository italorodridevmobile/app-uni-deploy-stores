
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../config/colors/colors.dart';
import '../../../../../../config/fonts/fonts.dart';
import '../../../../../../data/models/collaborator/notice_resumed.model.dart';
import '../../../../../../routers/app_routers.dart';
import '../../../../../utils/extensions/convert.extencion.dart';
import '../../../../../utils/extensions/date_time_extensions.dart';

class CardNoticeTotal extends StatelessWidget {
  CardNoticeTotal({super.key, required this.data});

  final double PROPORTION_CARD_VIDEO = 0.409669211;

  final NoticeResumedModel data;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColor.neutral2,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
              child: InkWell(
                onTap: () {
                  Get.toNamed(
                    RoutesApp.DETALHES_NOTICIA,
                    arguments: {
                      "idNotice": data.id
                    }
                  );
                },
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
          ),
          Container(
            padding: EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (data.titleCategory != null)
                  Text(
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
                    color: AppColor.pantone7722C,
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
