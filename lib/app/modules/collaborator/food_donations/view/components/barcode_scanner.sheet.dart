import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../utils/components/button_app.component.dart';
import '../../../../utils/components/text_app.component.dart';

/// Lê o código de barras da embalagem pela câmera, com digitação manual como
/// alternativa (câmera negada, código danificado). Fecha devolvendo o código.
class BarcodeScannerSheet extends StatefulWidget {
  const BarcodeScannerSheet({super.key});

  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const BarcodeScannerSheet(),
    );
  }

  @override
  State<BarcodeScannerSheet> createState() => _BarcodeScannerSheetState();
}

class _BarcodeScannerSheetState extends State<BarcodeScannerSheet> {
  final MobileScannerController _scanner = MobileScannerController(
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.itf14,
    ],
  );
  final TextEditingController _manual = TextEditingController();
  bool _done = false;

  @override
  void dispose() {
    _scanner.dispose();
    _manual.dispose();
    super.dispose();
  }

  void _finish(String? code) {
    final value = code?.replaceAll(RegExp(r'\D'), '') ?? '';
    if (_done || value.isEmpty) return;
    _done = true;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextAppComponent(
                value: 'Aponte a câmera para o código de barras',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColor.pantone7722C,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 260,
                  child: MobileScanner(
                    controller: _scanner,
                    onDetect: (capture) =>
                        _finish(capture.barcodes.firstOrNull?.rawValue),
                    errorBuilder: (context, error) => Container(
                      color: AppColor.neutral4,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(24),
                      child: TextAppComponent(
                        value:
                            'Não foi possível usar a câmera. '
                            'Digite o código abaixo.',
                        fontSize: 13,
                        color: AppColor.neutral1,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextAppComponent(
                value: 'Ou digite os números do código',
                fontSize: 13,
                color: AppColor.neutral1,
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _manual,
                keyboardType: TextInputType.number,
                maxLength: 14,
                decoration: InputDecoration(
                  hintText: 'Ex.: 7891234567895',
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onSubmitted: _finish,
              ),
              const SizedBox(height: 12),
              ButtonAppComponent(
                label: 'Buscar produto',
                color: AppColor.pantone348C,
                textColor: Colors.white,
                onPressed: () => _finish(_manual.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
