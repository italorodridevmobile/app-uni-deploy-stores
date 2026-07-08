import 'dart:io';
import 'dart:typed_data';

import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/popup_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/snackbar_app.component.dart';
import 'package:dio/dio.dart';
import 'package:external_path/external_path.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import 'toolbars/toolbar_app.component.dart';

class PreviewPDFComponent extends StatefulWidget {
  String? title;
  String? url;
  bool isNetwork;

  PreviewPDFComponent({
    super.key,
    required this.title,
    required this.url,
    required this.isNetwork,
  });

  @override
  State<PreviewPDFComponent> createState() => _PreviewPDFComponentState();
}

class _PreviewPDFComponentState extends State<PreviewPDFComponent> {
  bool get isImage {
    final path = widget.url?.toLowerCase() ?? '';
    return path.endsWith('.jpg') ||
        path.endsWith('.jpeg') ||
        path.endsWith('.png');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColor.pantone348C,
        onPressed: () async {
          if (isImage) {
            await saveImage(context);
          } else {
            if (widget.isNetwork) {
              await downloadPdfNetwork(context, widget.title.toString());
            } else {
              await downloadPdfToDocuments(
                context: context,
                fileName: widget.title.toString(),
                sourcePath: widget.url.toString(),
              );
            }
          }
        },
        child: Icon(Icons.download, color: Colors.white),
      ),
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: Size(double.infinity, 0),
          child: ToolbarAppComponent(
            onPressedMenu: () {},
            onPressedBack: () => Navigator.pop(context),
            showMenu: false,
            title: widget.title ?? 'Visualizador',
          ),
        ),
      ),
      body: SafeArea(
        child: isImage
            ? buildImage()
            : (widget.isNetwork
                  ? SfPdfViewer.network(widget.url.toString())
                  : SfPdfViewer.file(File(widget.url.toString()))),
      ),
    );
  }

  Widget buildImage() {
    if (widget.isNetwork) {
      return Image.network(widget.url!, fit: BoxFit.contain);
    } else {
      return Image.file(File(widget.url!), fit: BoxFit.contain);
    }
  }

  Future<void> downloadPdfNetwork(BuildContext context, String nameFile) async {
    try {
      final documentsPath =
          await ExternalPath.getExternalStoragePublicDirectory(
            ExternalPath.DIRECTORY_DOCUMENTS,
          );

      final path =
          "$documentsPath/${nameFile.trim()}_${DateTime.now().millisecondsSinceEpoch}.pdf";

      await Dio().download(widget.url!, path);

      await PopupAppComponent.show(
        context,
        titleText: 'Download Concluído',
        contentText: 'Arquivo salvo em Documentos.',
        titleButton: 'OK',
        onPressedConfirm: () => Navigator.pop(context),
      );
    } catch (e) {
      await SnackbarAppComponent.show(context, text: 'Erro ao baixar PDF.');
    }
  }

  Future<void> downloadPdfToDocuments({
    required BuildContext context,
    required String fileName,
    required String sourcePath,
  }) async {
    try {
      final sourceFile = File(sourcePath);

      final documentsPath =
          await ExternalPath.getExternalStoragePublicDirectory(
            ExternalPath.DIRECTORY_DOCUMENTS,
          );

      final newPath =
          "$documentsPath/${fileName}_${DateTime.now().millisecondsSinceEpoch}.pdf";

      await sourceFile.copy(newPath);

      await PopupAppComponent.show(
        context,
        titleText: 'Download Concluído',
        contentText: 'Arquivo salvo em Documentos.',
        titleButton: 'OK',
        onPressedConfirm: () => Navigator.pop(context),
      );
    } catch (e) {
      await SnackbarAppComponent.show(
        context,
        text: 'Erro ao salvar documento',
      );
    }
  }

  Future<void> saveImage(BuildContext context) async {
    try {
      Uint8List bytes;

      if (widget.isNetwork) {
        final response = await Dio().get(
          widget.url!,
          options: Options(responseType: ResponseType.bytes),
        );

        bytes = Uint8List.fromList(response.data);
      } else {
        final file = File(widget.url!);
        bytes = await file.readAsBytes();
      }

      final picturesPath = await ExternalPath.getExternalStoragePublicDirectory(
        ExternalPath.DIRECTORY_PICTURES,
      );

      final fileName =
          "${widget.title ?? 'imagem'}_${DateTime.now().millisecondsSinceEpoch}.jpg";

      final fullPath = "$picturesPath/$fileName";

      final file = File(fullPath);
      await file.writeAsBytes(bytes);

      await PopupAppComponent.show(
        context,
        titleText: 'Imagem salva',
        contentText: 'Salvo em:\n$fullPath',
        titleButton: 'OK',
        onPressedConfirm: () => Navigator.pop(context),
      );
    } catch (e) {
      await SnackbarAppComponent.show(context, text: 'Erro ao salvar imagem');
    }
  }
}
