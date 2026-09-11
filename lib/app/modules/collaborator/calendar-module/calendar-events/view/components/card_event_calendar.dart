import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_loader_flutter/image_loader_flutter.dart';

import '../../../../../../config/colors/colors.dart';
import '../../../../../../config/fonts/fonts.dart';
import '../../../../../../data/models/collaborator/media.model.dart';
import '../../../../../utils/extensions/convert.extencion.dart';
import '../../../../../utils/extensions/date_time_extensions.dart';

class CardEventCalendar extends StatelessWidget {
  CardEventCalendar({super.key, required this.onPressed, required this.data});

  Function() onPressed;
  final MediaModel data;

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: EdgeInsets.only(right: 10, left: 10, top: 10),
        height: 265,
        width: Get.width - 50,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
      onTap: () {
        onPressed();
      },
      child: Stack(
          children: [
            // Fundo
            FutureBuilder(
              future: loadImage(data.bg.toString()),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Icon(Icons.image, size: 50);
                }
                return ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: ImageLoaderFlutterWidgets(
                    onTap: false,
                    circle: false,
                    radius: 0,
                    image: snapshot.data!.path,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    bgColor: AppColor.pantone7722C,
                    placeHolderWidget: Icon(Icons.photo, color: Colors.white),
                  ),
                );
              },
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
                    'Data do evento: ${DateTimeExtensions.formatDate(
                      data.time.toString(),
                      'dd/MM/yyyy',
                    )}',
                    style: TextStyle(
                      fontFamily: AppFont.UnimedSlab,
                      fontWeight: FontWeight.w600,
                      color: AppColor.highlight4,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    'Ver mais detalhes',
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
      data.date.toString(),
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
