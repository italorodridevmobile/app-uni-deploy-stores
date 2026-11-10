import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../utils/components/alerts/error_screen.dart';
import '../../../../utils/components/progress_app.component.dart';
import '../../../../utils/components/text_app.component.dart';
import '../controller/detail_gallery.controller.dart';

class DetailGalleryPage extends GetView<DetailGalleryController> {
  const DetailGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return Center(child: ProgressAppComponent());
          }

          if (controller.errorMessage.value != null) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: ErrorScreen(
                title: controller.errorMessage.value!,
                showButtonBack: true,
                tryAgainFunction: () {
                  controller.loadGallery();
                },
              ),
            );
          }
          return SingleChildScrollView(
            controller: controller.scrollController,
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(24),
                            bottomRight: Radius.circular(24),
                          ),
                          child: Image.network(
                            'https://intranet.unimedjp.com.br/arquivos/galeria/${controller.galleryFull.value!.bigPhotoUrl}',
                            width: double.infinity,
                            height: 265,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return SizedBox(
                                height: 265,
                                width: double.infinity,
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 100),
                                  child: Center(child: ProgressAppComponent()),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 265,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: AppColor.neutral2,
                                  borderRadius: BorderRadius.only(
                                    bottomLeft: Radius.circular(24),
                                    bottomRight: Radius.circular(24),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: double.infinity,
                      height: 130,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.black, Colors.transparent],
                          stops: [0.08, 0.50],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 20,
                      left: 20,
                      child: Row(
                        children: [
                          IconButton(
                            iconSize: 20,
                            onPressed: () {
                              Get.back();
                            },
                            icon: Icon(
                              Icons.arrow_back_ios,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 0,
                      left: 0,
                      bottom: -50,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          constraints: BoxConstraints(
                            maxWidth: Get.width * 0.8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.pantone348C,
                            borderRadius: BorderRadius.all(Radius.circular(24)),
                            image: DecorationImage(
                              image: AssetImage(
                                "assets/images/background_card_checkin_rewards.png",
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: TextComponent(
                            textAlign: TextAlign.center,
                            value: controller.galleryFull.value!.title,
                            color: Colors.white,
                            fontSize: 22,
                            fontFamily: AppFont.UnimedSlab,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 75),
                Divider(height: 1, color: AppColor.neutral2),
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: SizedBox(
                    height: 150,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: controller.galleryFull.value!.photos.length,
                      itemBuilder: (context, index) {
                        final id = controller.galleryFull.value!.id;
                        final photo =
                            controller.galleryFull.value!.photos[index];
                        return Row(
                          children: [
                            SizedBox(width: index == 0 ? 18 : 12),
                            InkWell(
                              onTap: () {
                                Get.dialog(
                                  Stack(
                                    children: [
                                      InteractiveViewer(
                                        constrained: false,
                                        minScale: 0.5,
                                        maxScale: 4,
                                        child: SizedBox(
                                          width: MediaQuery.of(
                                            context,
                                          ).size.width,
                                          height: MediaQuery.of(
                                            context,
                                          ).size.height,
                                          child: Center(
                                            child: Image.network(
                                              'https://intranet.unimedjp.com.br/arquivos/galeria/$id/${photo.photo}',
                                              width: Get.width,
                                              fit: BoxFit.fitWidth,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        color: Colors.black.withAlpha(70),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.all(
                                                8.0,
                                              ),
                                              child: IconButton(
                                                icon: const Icon(
                                                  Icons.close,
                                                  color: Colors.white,
                                                  size: 30,
                                                ),
                                                onPressed: () => Get.back(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  barrierDismissible: true,
                                  barrierColor: Colors.black.withAlpha(200),
                                );
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadiusGeometry.circular(16),
                                child: Image.network(
                                  'https://intranet.unimedjp.com.br/arquivos/galeria/$id/${photo.photo}',
                                ),
                              ),
                            ),
                            if (index ==
                                controller.galleryFull.value!.photos.length - 1)
                              SizedBox(width: 18),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsGeometry.all(10),
                  child: Html(
                    data: controller.galleryFull.value!.text,
                    extensions: [],
                    onLinkTap: (url, attributes, element) async {
                      if (url != null) {
                        try {
                          if (Platform.isIOS) {
                            await launchUrl(Uri.parse(url));
                          } else {
                            await launchUrl(Uri.parse(url));
                          }
                        } catch (_) {}
                      }
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsetsGeometry.only(
                    left: 16,
                    right: 16,
                    top: 8,
                    bottom: 8,
                  ),
                  child: Container(
                    padding: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColor.highlight4.withAlpha(60),
                      border: Border.all(color: AppColor.pantone7722C),
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    child: TextAppComponent(
                      fontWeight: FontWeight.w800,
                      color: AppColor.pantone7722C,
                      value:
                          'Fonte: Todas as postagens de notícias e galerias de fotos estão integradas ao portal de intranet da Unimed João Pessoa e são publicadas pelo Departamento de Comunicação Interna.',
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
