import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../data/models/collaborator/central_download.model.dart';
import '../../../../utils/components/preview_pdf.component.dart';
import '../../../../utils/components/text_app.component.dart';

class CardCentralDownloadComponent extends StatefulWidget {
  final CentralDownloadModel data;

  const CardCentralDownloadComponent({super.key, required this.data});

  @override
  State<CardCentralDownloadComponent> createState() =>
      _CardCentralDownloadComponentState();
}

class _CardCentralDownloadComponentState
    extends State<CardCentralDownloadComponent> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20),
      child: Card(
        elevation: 0,
        color: AppColor.highlight6.withAlpha(80),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColor.highlight6.withAlpha(50),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsetsGeometry.only(
                    left: 20,
                    right: 20,
                    top: 10,
                    bottom: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: TextAppComponent(
                          value: widget.data.title.toString(),
                          fontWeight: FontWeight.w800,
                          color: AppColor.pantone7722C,
                          fontSize: 14,
                        ),
                      ),
                      Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: AppColor.pantone348C,
                        size: 25,
                      ),
                    ],
                  ),
                ),
              ),
              if (_isExpanded) ...[
                const SizedBox(height: 12),

                Padding(
                  padding: EdgeInsetsGeometry.only(
                    left: 20,
                    right: 20,
                    top: 10,
                    bottom: 20,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextAppComponent(
                        fontWeight: FontWeight.w800,
                        value: widget.data.title.toString(),
                        color: AppColor.pantone7722C,
                        fontSize: 14,
                      ),
                      TextAppComponent(
                        value: widget.data.description.toString(),
                        color: AppColor.neutral1,
                        fontSize: 14,
                      ),
                      TextButton(
                        onPressed: () {
                          if (widget.data.isMovie == true) {
                            openLink(widget.data.url);
                          } else {
                            toPreviewPDF(
                              context,
                              widget.data.title.toString(),
                              widget.data.url.toString(),
                              true,
                            );
                          }
                        },
                        child: TextAppComponent(
                          value: widget.data.isMovie == true
                              ? 'Assistir'
                              : 'Ver documento',
                          color: AppColor.pantone348C,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void toPreviewPDF(
    BuildContext context,
    String title,
    String url,
    bool isNetwork,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            PreviewPDFComponent(title: title, url: url, isNetwork: isNetwork),
      ),
    );
  }

  openLink(url) async {
    await launchUrl(Uri.parse(url));
  }
}
