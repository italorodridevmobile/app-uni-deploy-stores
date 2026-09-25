import 'dart:io';
import 'dart:typed_data';

import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/popup_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/snackbar_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/progress_app.component.dart';
import 'package:dio/dio.dart';
import 'package:external_path/external_path.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import 'toolbars/toolbar_app.component.dart';

class PreviewPDFComponent extends StatefulWidget {
  String? title;
  String? url;
  bool isNetwork;
  bool isAsset;

  PreviewPDFComponent({
    super.key,
    required this.title,
    required this.url,
    required this.isNetwork,
    this.isAsset = false,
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

  late bool isLoadingDocument = !isImage;
  bool isDownloading = false;

  Future<void> onDownload() async {
    setState(() => isDownloading = true);
    try {
      if (isImage) {
        await saveImage(context);
      } else if (widget.isAsset) {
        await downloadPdfAsset(
          context: context,
          fileName: widget.title.toString(),
          assetPath: widget.url.toString(),
        );
      } else if (widget.isNetwork) {
        await downloadPdfNetwork(context, widget.title.toString());
      } else {
        await downloadPdfToDocuments(
          context: context,
          fileName: widget.title.toString(),
          sourcePath: widget.url.toString(),
        );
      }
    } finally {
      if (mounted) setState(() => isDownloading = false);
    }
  }

  void onDocumentLoaded(PdfDocumentLoadedDetails details) {
    if (mounted) setState(() => isLoadingDocument = false);
  }

  void onDocumentLoadFailed(PdfDocumentLoadFailedDetails details) {
    if (!mounted) return;
    setState(() => isLoadingDocument = false);
    SnackbarAppComponent.show(context, text: 'Erro ao carregar documento.');
  }

  Widget buildLoading() {
    return Center(
      child: ProgressAppComponent(),
    );
  }

  Widget buildPdf() {
    final url = widget.url.toString();
    if (widget.isAsset) {
      return SfPdfViewer.asset(
        url,
        onDocumentLoaded: onDocumentLoaded,
        onDocumentLoadFailed: onDocumentLoadFailed,
      );
    } else if (widget.isNetwork) {
      return SfPdfViewer.network(
        url,
        onDocumentLoaded: onDocumentLoaded,
        onDocumentLoadFailed: onDocumentLoadFailed,
      );
    } else {
      return SfPdfViewer.file(
        File(url),
        onDocumentLoaded: onDocumentLoaded,
        onDocumentLoadFailed: onDocumentLoadFailed,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColor.pantone348C,
        onPressed: isDownloading ? null : onDownload,
        child: isDownloading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Icon(Icons.download, color: Colors.white),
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
            : Stack(
                children: [
                  buildPdf(),
                  if (isLoadingDocument) buildLoading(),
                ],
              ),
      ),
    );
  }

  Widget buildImage() {
    if (widget.isAsset) {
      return Image.asset(widget.url!, fit: BoxFit.contain);
    } else if (widget.isNetwork) {
      return Image.network(
        widget.url!,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : buildLoading(),
        errorBuilder: (context, error, stackTrace) =>
            Center(child: Text('Erro ao carregar imagem.')),
      );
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

  Future<void> downloadPdfAsset({
    required BuildContext context,
    required String fileName,
    required String assetPath,
  }) async {
    try {
      final data = await rootBundle.load(assetPath);

      final documentsPath =
          await ExternalPath.getExternalStoragePublicDirectory(
            ExternalPath.DIRECTORY_DOCUMENTS,
          );

      final newPath =
          "$documentsPath/${fileName.trim()}_${DateTime.now().millisecondsSinceEpoch}.pdf";

      await File(newPath).writeAsBytes(data.buffer.asUint8List());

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

      if (widget.isAsset) {
        final data = await rootBundle.load(widget.url!);
        bytes = data.buffer.asUint8List();
      } else if (widget.isNetwork) {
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
