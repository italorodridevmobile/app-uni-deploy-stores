import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';

/// Bottom sheet para editar a bio (até 150 caracteres).
class EditBioSheet extends StatefulWidget {
  const EditBioSheet({super.key, required this.initial, required this.onSave});

  static const int maxLength = 150;

  final String? initial;

  /// Devolve a mensagem de erro, ou null se salvou.
  final Future<String?> Function(String text) onSave;

  static Future<void> show(
    BuildContext context, {
    required String? initial,
    required Future<String?> Function(String text) onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColor.neutral5,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => EditBioSheet(initial: initial, onSave: onSave),
    );
  }

  @override
  State<EditBioSheet> createState() => _EditBioSheetState();
}

class _EditBioSheetState extends State<EditBioSheet> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initial ?? '',
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.onSave(_text.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            'Editar bio',
            style: TextStyle(
              fontSize: 18,
              fontFamily: AppFont.UnimedSlab,
              fontWeight: FontWeight.w700,
              color: AppColor.pantone7722C,
            ),
          ),
          TextField(
            controller: _text,
            autofocus: true,
            maxLength: EditBioSheet.maxLength,
            minLines: 3,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Conte um pouco sobre você para os colegas',
              errorText: _error,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColor.pantone348C),
              ),
            ),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              backgroundColor: AppColor.pantone348C,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Salvar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
