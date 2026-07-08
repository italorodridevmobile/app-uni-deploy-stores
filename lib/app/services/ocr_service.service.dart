import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/snackbar_app.component.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:pdf/pdf.dart';

class OcrService extends GetxService {
  Future<OcrService> init() async => this;

  final TextRecognizer _textRecognizer = TextRecognizer();
  DocumentScanner? _documentScanner;
  ValueNotifier<DocumentScanningResult?> scannerResult = ValueNotifier(null);

  File? imageScanned;

  @override
  void onClose() {
    _textRecognizer.close();
    _documentScanner?.close();
    super.onClose();
  }

  Future<void> startScan(DocumentFormat format) async {
    try {
      scannerResult.value = null;

      _documentScanner?.close();

      _documentScanner = DocumentScanner(
        options: DocumentScannerOptions(
          mode: ScannerMode.full,
          isGalleryImport: true,
          pageLimit: 1,
        ),
      );

      final result = await _documentScanner?.scanDocument();

      if (result != null) {
        scannerResult.value = result;
      }
    } catch (e) {
      await SnackbarAppComponent.show(
        Get.context!,
        text: 'Escaneamento cancelado',
      );
    }
  }

  Future<Rect> mapRectImageToPdf({
    required Uint8List imageBytes,
    required Rect imageRect,
    PdfPageFormat pageFormat = PdfPageFormat.a4,
  }) async {
    final ui.Image decoded = await decodeImageFromList(imageBytes);

    final double imgW = decoded.width.toDouble();
    final double imgH = decoded.height.toDouble();

    final double pageW = pageFormat.width;
    final double pageH = pageFormat.height;

    final double scale = math.min(pageW / imgW, pageH / imgH);

    final double renderedW = imgW * scale;
    final double renderedH = imgH * scale;

    final double offsetX = (pageW - renderedW) / 2.0;
    final double offsetY = (pageH - renderedH) / 2.0;

    final double left = offsetX + imageRect.left * scale;
    final double top = offsetY + imageRect.top * scale;
    final double width = imageRect.width * scale;
    final double height = imageRect.height * scale;

    return Rect.fromLTWH(left, top, width, height);
  }

  Future<Rect?> findSignatureBox(File imageFile, String query) async {
    final inputImage = InputImage.fromFile(imageFile);
    final recognizedText = await _textRecognizer.processImage(inputImage);

    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        if (line.text.toLowerCase().contains(query)) {
          return line.boundingBox;
        }
      }
    }

    return null;
  }

  Future<void> saveScannedFile({
    required BuildContext context,
    required String fileName,
    required Function(String uri) onSuccess,
    required Function onError,
  }) async {
    try {
      final result = scannerResult.value;

      if (result == null) {
        onError();
        throw Exception("Nenhum documento escaneado");
      }

      String sourcePath;

      if (result.images!.isNotEmpty) {
        sourcePath = result.images!.first;
      } else if (result.pdf != null) {
        sourcePath = result.pdf!.uri;
      } else {
        onError();
        throw Exception("Arquivo inválido");
      }

      onSuccess(sourcePath);
    } catch (e) {
      onError();
    }
  }
}
