import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../services/ocr_service.service.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/preview_pdf.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/scandocument.controller.dart';

class ScanDocumentsPage extends GetView<ScanDocumentsController> {
  final OcrService ocrService = Get.find<OcrService>();

  ScanDocumentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: Size(double.infinity, 0),
          child: ToolbarAppComponent(
            onPressedMenu: () {},
            title: "Dig. de documentos",
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            children: [
              SizedBox(height: 30),
              TextAppComponent(
                value: 'Digitalização de documentos',
                color: AppColor.pantone348C,
                fontSize: 24,
                fontFamily: AppFont.UnimedSlab,
                fontWeight: FontWeight.w300,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              TextAppComponent(
                fontWeight: FontWeight.w400,
                fontSize: 16,
                textAlign: TextAlign.center,
                fontFamily: AppFont.UnimedSans,
                color: AppColor.pantone7722C,
                value:
                    'Use esta ferramenta para escanear e digitalizar documentos, facilitando o envio ao RH quando necessário.',
              ),
              Spacer(),

              ValueListenableBuilder(
                valueListenable: ocrService.scannerResult,
                builder: (context, value, child) {
                  if (value != null) {
                    return Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(20),
                          child: Column(
                            children: [
                              TextAppComponent(
                                textAlign: TextAlign.center,
                                value: 'Seu documento está pronto!',
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                fontFamily: AppFont.UnimedSans,
                                color: AppColor.pantone348C,
                              ),
                              TextAppComponent(
                                textAlign: TextAlign.center,
                                value:
                                    'Agora você pode visualizá-lo ou salvá-lo no seu dispositivo.',
                                fontSize: 16,
                                color: AppColor.neutral1,
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 10),
                        SizedBox(
                          width: 250,
                          child: ButtonAppComponent(
                            label: 'Visualizar documento',
                            color: AppColor.pantone382C,
                            textColor: AppColor.pantone7722C,
                            borderRadius: 100,
                            padding: const EdgeInsets.all(10),
                            onPressed: () {
                              ocrService.saveScannedFile(
                                context: context,
                                fileName: 'Documento',
                                onSuccess: (uri) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PreviewPDFComponent(
                                        title: 'Documento',
                                        url: uri,
                                        isNetwork: false,
                                      ),
                                    ),
                                  );
                                },
                                onError: () async {
                                  await SnackbarAppComponent.show(
                                    context,
                                    text: 'Erro ao carregar documento.',
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  }
                  return Container();
                },
              ),
              SizedBox(height: 50),
              ValueListenableBuilder(
                valueListenable: ocrService.scannerResult,
                builder: (context, value, child) {
                  return SizedBox(
                    width: 250,
                    child: ButtonAppComponent(
                      label: value != null
                          ? 'Escanear outro documento'
                          : 'Escanear documento',
                      color: AppColor.pantone348C,
                      textColor: Colors.white,
                      borderRadius: 100,
                      padding: const EdgeInsets.all(10),
                      onPressed: () {
                        ocrService.startScan(DocumentFormat.pdf);
                      },
                    ),
                  );
                },
              ),
              Spacer(),
              Padding(
                padding: EdgeInsets.all(20),
                child: TextAppComponent(
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  textAlign: TextAlign.center,
                  fontFamily: AppFont.UnimedSans,
                  color: AppColor.neutral1,
                  value:
                      'Observação: seus documentos não são enviados para nossos servidores. Eles permanecem armazenados apenas no seu dispositivo.',
                ),
              ),
              SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
