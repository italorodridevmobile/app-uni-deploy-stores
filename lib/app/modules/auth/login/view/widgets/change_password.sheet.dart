import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../services/authentication.service.dart';
import '../../../../utils/components/alerts/alert_message_screen_app.component.dart';
import '../../../../utils/components/alerts/snackbar_app.component.dart';
import '../../../../utils/components/button_app.component.dart';
import '../../../../utils/components/inputs/input_app.component.dart';
import '../../../../utils/components/progress_app.component.dart';
import '../../../../utils/components/text_app.component.dart';

/// Bottom sheet de troca **obrigatória** de senha do cooperado.
///
/// Aberta pela tela de login logo após um `authenticateCoop` bem-sucedido
/// quando `must_change_password` (coluna `tb_cooperados.precisa_trocar_senha`)
/// está ativo. Enquanto a troca não for concluída o usuário não avança para o
/// app: a sheet não pode ser dispensada (`PopScope(canPop: false)`,
/// `isDismissible: false`, `enableDrag: false`, sem botão de fechar).
///
/// Retorna a **nova senha** via [Navigator.pop] somente quando a troca foi
/// concluída com sucesso (o backend zera `precisa_trocar_senha`); o chamador a
/// repassa ao restante do login (ex.: gravação da credencial de biometria).
/// Qualquer outra saída resolve com `null` — o chamador deve abortar o login.
class ChangePasswordSheet extends StatefulWidget {
  const ChangePasswordSheet({
    super.key,
    required this.username,
    required this.currentPassword,
  });

  /// Username do cooperado (o que foi digitado no login). Vira path param em
  /// `PUT /profile/cooperado/{username}`.
  final String username;

  /// Senha temporária usada para autenticar agora. Pré-preenche o campo "senha
  /// atual" — a API exige `currentPassword` e o usuário acabou de informá-la.
  final String currentPassword;

  /// Abre a sheet. Resolve com a nova senha quando a troca foi concluída, ou
  /// `null` caso contrário.
  static Future<String?> show(
    BuildContext context, {
    required String username,
    required String currentPassword,
  }) async {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      useSafeArea: true,
      backgroundColor: AppColor.neutral5,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ChangePasswordSheet(
        username: username,
        currentPassword: currentPassword,
      ),
    );
  }

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet> {
  static const int _minLength = 8;

  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _loading = false;
  String? _serverError;

  @override
  void initState() {
    super.initState();
    _currentCtrl.text = widget.currentPassword;
  }

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  bool get _currentValid => _currentCtrl.text.isNotEmpty;

  bool get _newValid => _newCtrl.text.length >= _minLength;

  bool get _newIsDifferent =>
      _newCtrl.text.isEmpty || _newCtrl.text != _currentCtrl.text;

  bool get _confirmValid =>
      _confirmCtrl.text.isNotEmpty && _confirmCtrl.text == _newCtrl.text;

  bool get _formValid =>
      _currentValid && _newValid && _newIsDifferent && _confirmValid;

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!_formValid || _loading) return;

    setState(() {
      _loading = true;
      _serverError = null;
    });

    final res = await Get.find<AuthenticationService>().changeCooperadoPassword(
      username: widget.username,
      currentPassword: _currentCtrl.text,
      newPassword: _newCtrl.text,
    );

    if (!mounted) return;

    if (res.statusCode == 200 || res.statusCode == 201 || res.statusCode == 204) {
      final newPassword = _newCtrl.text;
      Navigator.of(context).pop(newPassword);
      SnackbarAppComponent.show(
        Get.context!,
        text: 'Senha alterada com sucesso!',
      );
      return;
    }

    setState(() {
      _loading = false;
      _serverError = _messageFor(res);
    });
  }

  String _messageFor(Response res) {
    final body = res.body;
    if (body is Map && body['message'] != null) {
      return body['message'].toString();
    }
    switch (res.statusCode) {
      case 401:
        return 'Senha atual incorreta.';
      case 400:
        return 'Verifique os dados informados e tente novamente.';
      case null:
        return 'Sem conexão com o servidor. Tente novamente.';
      default:
        return 'Não foi possível alterar a senha. Tente novamente: Erro ${res.statusCode}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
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
                  value: 'Troca de senha obrigatória',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColor.pantone7722C,
                  fontFamily: AppFont.UnimedSans,
                ),
                const SizedBox(height: 8),
                TextAppComponent(
                  value:
                      'Você está usando uma senha temporária. Defina uma nova '
                      'senha para continuar acessando o aplicativo.',
                  fontSize: 14,
                  color: AppColor.neutral1,
                  fontFamily: AppFont.UnimedSans,
                ),
                const SizedBox(height: 20),
                InputTextAppComponent(
                  textEditingController: _currentCtrl,
                  labelText: 'Senha atual (temporária)',
                  hintText: 'Informe sua senha atual',
                  obscureText: true,
                  textInputAction: TextInputAction.next,
                  accentColor: AppColor.pantone348C,
                  onChanged: (_) => setState(() => _serverError = null),
                  validator: (value) => value.isNotEmpty,
                ),
                const SizedBox(height: 16),
                InputTextAppComponent(
                  textEditingController: _newCtrl,
                  labelText: 'Nova senha',
                  hintText: 'Mínimo de $_minLength caracteres',
                  helperText: !_newIsDifferent
                      ? 'A nova senha deve ser diferente da atual.'
                      : 'Use ao menos $_minLength caracteres.',
                  obscureText: true,
                  textInputAction: TextInputAction.next,
                  accentColor: AppColor.pantone348C,
                  onChanged: (_) => setState(() => _serverError = null),
                  validator: (value) =>
                      value.length >= _minLength &&
                      (value.isEmpty || value != _currentCtrl.text),
                ),
                const SizedBox(height: 16),
                InputTextAppComponent(
                  textEditingController: _confirmCtrl,
                  labelText: 'Confirmar nova senha',
                  hintText: 'Repita a nova senha',
                  helperText: _confirmCtrl.text.isNotEmpty && !_confirmValid
                      ? 'As senhas não conferem.'
                      : null,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  accentColor: AppColor.pantone348C,
                  onChanged: (_) => setState(() => _serverError = null),
                  onSubmitted: (_) => _submit(),
                  validator: (value) =>
                      value.isNotEmpty && value == _newCtrl.text,
                ),
                const SizedBox(height: 16),
                if (_serverError != null) ...[
                  AlertScreenApp(
                    title: 'Não foi possível alterar',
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
                        ? const SizedBox(
                            height: 48,
                            child: ProgressAppComponent(),
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: ButtonAppComponent(
                              label: 'Alterar senha',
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
      ),
    );
  }
}
