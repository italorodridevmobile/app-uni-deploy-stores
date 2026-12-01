import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../services/authentication.service.dart';
import '../../../../../services/config.service.dart';
import '../../../../utils/components/alerts/alert_message_screen_app.component.dart';
import '../../../../utils/components/alerts/snackbar_app.component.dart';
import '../../../../utils/components/button_app.component.dart';
import '../../../../utils/components/inputs/input_app.component.dart';
import '../../../../utils/components/progress_app.component.dart';
import '../../../../utils/components/text_app.component.dart';

/// "Reportar um problema" da tela de login: grava em tb_report (POST /reports,
/// sem token), para quem não consegue entrar no app.
class ReportProblemSheet extends StatefulWidget {
  const ReportProblemSheet({super.key, this.initialUsername = ''});

  /// Usuário já digitado no login, para não precisar digitar de novo.
  final String initialUsername;

  static Future<void> show(
    BuildContext context, {
    String initialUsername = '',
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColor.neutral5,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ReportProblemSheet(initialUsername: initialUsername),
    );
  }

  @override
  State<ReportProblemSheet> createState() => _ReportProblemSheetState();
}

class _ReportProblemSheetState extends State<ReportProblemSheet> {
  /// Mesmo limite de ReportRequest.description no backend.
  static const int _maxDescription = 1000;

  final _userCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  bool _loading = false;
  String? _serverError;

  @override
  void initState() {
    super.initState();
    _userCtrl.text = widget.initialUsername;
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _contactCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  bool get _formValid =>
      _userCtrl.text.trim().isNotEmpty &&
      _descriptionCtrl.text.trim().isNotEmpty;

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!_formValid || _loading) return;

    setState(() {
      _loading = true;
      _serverError = null;
    });

    final contact = _contactCtrl.text.trim();
    final res = await Get.find<AuthenticationService>().reportProblem(
      username: _userCtrl.text.trim(),
      contact: contact.isEmpty ? null : contact,
      description: _descriptionCtrl.text.trim(),
      platform: Platform.isIOS ? 'ios' : 'android',
      appVersion: Get.isRegistered<ConfigService>()
          ? Get.find<ConfigService>().versionName.value
          : null,
    );

    if (!mounted) return;

    if (res.statusCode == 200 || res.statusCode == 201) {
      Navigator.of(context).pop();
      SnackbarAppComponent.show(
        Get.context!,
        text: 'Problema reportado! Nossa equipe vai analisar.',
      );
      return;
    }

    setState(() {
      _loading = false;
      _serverError = _messageFor(res);
    });
  }

  String _messageFor(Response res) {
    switch (res.statusCode) {
      case 400:
        return 'Verifique os dados informados e tente novamente.';
      case 429:
        return 'Muitas tentativas. Aguarde um instante e tente de novo.';
      case null:
        return 'Sem conexão com o servidor. Tente novamente.';
      default:
        Get.log(
          'ReportProblemSheet: falha ao reportar (status ${res.statusCode})',
          isError: true,
        );
        return 'Não foi possível enviar. Tente novamente em instantes.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColor.neutral2,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextAppComponent(
                value: 'Reportar um problema',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColor.pantone7722C,
                fontFamily: AppFont.UnimedSans,
              ),
              const SizedBox(height: 8),
              TextAppComponent(
                value:
                    'Não está conseguindo acessar o app? Conte o que está '
                    'acontecendo e nossa equipe vai analisar.',
                fontSize: 14,
                color: AppColor.neutral1,
                fontFamily: AppFont.UnimedSans,
              ),
              const SizedBox(height: 20),
              InputTextAppComponent(
                textEditingController: _userCtrl,
                labelText: 'Usuário',
                hintText: 'Informe seu usuário',
                textInputAction: TextInputAction.next,
                accentColor: AppColor.pantone348C,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9._-]')),
                ],
                onChanged: (_) => setState(() => _serverError = null),
                validator: (value) => value.trim().isNotEmpty,
              ),
              const SizedBox(height: 16),
              InputTextAppComponent(
                textEditingController: _contactCtrl,
                labelText: 'Telefone ou e-mail para contato (opcional)',
                hintText: 'Como podemos falar com você',
                textInputAction: TextInputAction.next,
                accentColor: AppColor.pantone348C,
                maxLength: 150,
                showConfirmation: false,
                onChanged: (_) => setState(() => _serverError = null),
              ),
              const SizedBox(height: 16),
              InputTextAppComponent(
                textEditingController: _descriptionCtrl,
                labelText: 'Descreva o problema',
                hintText: 'Ex.: voltei das férias e não consigo entrar',
                textInputType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                accentColor: AppColor.pantone348C,
                minLines: 4,
                maxLines: 8,
                maxLength: _maxDescription,
                onChanged: (_) => setState(() => _serverError = null),
                validator: (value) => value.trim().isNotEmpty,
              ),
              const SizedBox(height: 16),
              if (_serverError != null) ...[
                AlertScreenApp(
                  title: 'Não foi possível enviar',
                  description: [TextSpan(text: _serverError)],
                  theme: ThemeAlert.error,
                  canClose: true,
                  onPressedClosed: () => setState(() => _serverError = null),
                ),
                const SizedBox(height: 8),
              ],
              SizedBox(
                height: 64,
                child: Center(
                  child: _loading
                      ? const SizedBox(height: 48, child: ProgressAppComponent())
                      : SizedBox(
                          width: double.infinity,
                          child: ButtonAppComponent(
                            label: 'Enviar',
                            color: _formValid
                                ? AppColor.pantone382C
                                : AppColor.neutral2,
                            textColor: AppColor.secondary,
                            onPressed: _formValid ? () => _submit() : null,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
