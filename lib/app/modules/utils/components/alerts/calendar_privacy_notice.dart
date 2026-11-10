import 'package:flutter_crise/components/alert-dialog-popup.component.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';

/// Avisa que o lembrete vai para a agenda do aparelho (que pode sincronizar
/// com outras contas) antes de abrir o editor de eventos nativo.
Future<void> showCalendarPrivacyNotice({required Function onConfirm}) async {
  await AlertDialogPopupsComponent.show(
    Get.context!,
    imageUrl: '',
    titleText: 'Adicionar à agenda',
    contentText:
        'O lembrete será salvo na agenda do seu celular, que pode estar '
        'sincronizada com outras contas (ex.: Google, Outlook). Por '
        'privacidade, ele não terá detalhes de exames ou vacinas.',
    confirmText: 'Continuar',
    colorPrimary: AppColor.pantone348C,
    colorText: AppColor.pantone7722C,
    fontSizeTitle: 22,
    onPressedCancel: () {},
    onPressedConfirm: onConfirm,
  );
}
