import 'package:flutter/material.dart';

import '../../../../config/colors/colors.dart';

/// Rótulo e cor dos status que vêm do backend (em inglês) para exibição.
abstract class FoodDonationStatusEnum {
  static (String, Color) donation(String? status) => switch (status) {
    'PENDING' => ('Aguardando entrega', AppColor.pantone1585C),
    'PARTIALLY_RECEIVED' => ('Recebida em parte', AppColor.highlight2),
    'RECEIVED' => ('Recebida', AppColor.pantone348C),
    'REJECTED' => ('Não aceita', Colors.red.shade700),
    'CANCELLED' => ('Cancelada', AppColor.neutral1),
    'REVERSED' => ('Estornada', Colors.red.shade700),
    _ => ('', AppColor.neutral1),
  };

  static (String, Color) item(String? status) => switch (status) {
    'PENDING' => ('Aguardando', AppColor.pantone1585C),
    'ACCEPTED' => ('Aceito', AppColor.pantone348C),
    'PARTIALLY_ACCEPTED' => ('Aceito em parte', AppColor.highlight2),
    'REJECTED' => ('Não aceito', Colors.red.shade700),
    'CANCELLED' => ('Cancelado', AppColor.neutral1),
    _ => ('', AppColor.neutral1),
  };

  static (String, Color) need(String? status) => switch (status) {
    'NEEDED' => ('Precisando', Colors.red.shade700),
    'LOW_STOCK' => ('Pouco estoque', AppColor.pantone1585C),
    'TARGET_REACHED' => ('Meta atingida', AppColor.pantone348C),
    'EXCESS_INVENTORY' => ('Sobrando', AppColor.neutral1),
    _ => ('', AppColor.neutral1),
  };
}
