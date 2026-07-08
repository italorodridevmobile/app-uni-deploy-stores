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
import '../../../../utils/components/button_app.component.dart';
import '../../../../utils/components/progress_app.component.dart';
import '../../../../utils/extensions/date_time_extensions.dart';
import '../controller/detail_event.controller.dart';
import 'components/toolbar_detail_event.dart';

class DetailEventModal extends StatefulWidget {
  MediaModel data;

  DetailEventModal({super.key, required this.data});

  @override
  State<DetailEventModal> createState() => _DetailEventModalState();
}

class _DetailEventModalState extends State<DetailEventModal> {
  final ConfigService configService = Get.find<ConfigService>();
  final DetailEventController ctrl = DetailEventController();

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
                  ToolbarDetailEventComponent(
                    urlImage: widget.data.bg.toString(),
                    title: widget.data.title.toString().length > 80
                  ? '${widget.data.title.toString().substring(0, 80)}...'
                  : widget.data.title.toString(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsetsGeometry.only(left: 20, right: 20),
                          child: ButtonAppComponent(
                            label: "Marcar na minha agenda",
                            color: AppColor.pantone348C,
                            textColor: Colors.white,
                            padding: const EdgeInsets.all(0),
                            onPressed: () async {
                              ctrl.addMyCalendar(widget.data);
                            },
                          ),
                        ),
                      ),
                    ],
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
                            widget.data.time.toString(),
                            'dd/MM/yyyy',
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
