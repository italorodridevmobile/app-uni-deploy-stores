import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/collaborator/media.model.dart';
import '../../../../../services/config.service.dart';
import '../../../../utils/components/progress_app.component.dart';
import '../../../../utils/extensions/date_time_extensions.dart';
import '../controller/detail.controller.dart';
import 'components/toolbar_detail_post.dart';

class DetailPostModal extends StatefulWidget {
  MediaModel data;

  DetailPostModal({super.key, required this.data});

  @override
  State<DetailPostModal> createState() => _DetailPostModalState();
}

class _DetailPostModalState extends State<DetailPostModal> {
  final ConfigService configService = Get.find<ConfigService>();
  final DetailPostController ctrl = DetailPostController();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return LoadingOverlay(
        isLoading: configService.isLoading,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ToolbarDetailPostComponent(
                    urlImage: widget.data.bg.toString(),
                    title: widget.data.title.toString(),
                  ),
                  const SizedBox(height: 10),
                  Divider(height: 1, color: AppColor.neutral2),
                  Padding(
                    padding: EdgeInsetsGeometry.all(10),
                    child: Html(
                      data: widget.data.description.toString(),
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
                    padding: EdgeInsetsGeometry.only(left: 20),
                    child: Row(
                      children: [
                        Text(
                          DateTimeExtensions.formatDate(
                            widget.data.date.toString(),
                            'dd/MM/yyyy HH:mm',
                          ),
                          style: TextStyle(
                            fontFamily: AppFont.UnimedSlab,
                            fontWeight: FontWeight.w600,
                            color: AppColor.pantone382C,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
