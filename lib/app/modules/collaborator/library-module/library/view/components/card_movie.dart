import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_loader_flutter/image_loader_flutter.dart';

import '../../../../../../config/colors/colors.dart';
import '../../../../../../config/fonts/fonts.dart';
import '../../../../../../data/models/collaborator/media.model.dart';
import '../../../../../utils/extensions/convert.extencion.dart';
import 'pulsing_dot.dart';

class CardMovie extends StatelessWidget {
  CardMovie({super.key, required this.onPressed, required this.data});

  final double PROPORTION_CARD_VIDEO = 0.409669211;

  final Function onPressed;
  final MediaModel data;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        onPressed(data);
      },
      child: Container(
        height: 265,
        width: Get.width * PROPORTION_CARD_VIDEO,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
        child: Stack(
          children: [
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
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withAlpha(60),
                    Colors.black,
                  ],
                  stops: [0.0, 1.0],
                ),
              ),
            ),

            // AO VIVO
            if (data.isLive == true)
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  margin: EdgeInsets.all(5),
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(70),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    children: [
                      PulsingDot(),
                      const SizedBox(width: 6),
                      Text(
                        "AO VIVO",
                        style: TextStyle(
                          fontFamily: AppFont.UnimedSans,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 12,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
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
                    data.category.toString(),
                    style: TextStyle(
                      fontFamily: AppFont.UnimedSlab,
                      fontWeight: FontWeight.w600,
                      color: AppColor.success,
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
                    data.isLive == true ? "Evento ao vivo" : "${data.time} min",
                    style: TextStyle(
                      fontFamily: AppFont.UnimedSlab,
                      fontWeight: FontWeight.w600,
                      color: data.isLive == true
                          ? AppColor.pantone382C
                          : AppColor.background,
                      fontSize: 16,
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

  Future<File?> loadImage(String fileBase64) async {
    final file = await ConvertData.base64ToFile(
      fileBase64,
      '${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    return file;
  }
}
