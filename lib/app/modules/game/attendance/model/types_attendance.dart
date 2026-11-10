import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:flutter/material.dart';

enum StatusRoutineUser {
  constant,
  delayed,
  absent,
  nd;

  Color toColor() {
    switch (this) {
      case StatusRoutineUser.constant:
        return AppColor.success;
      case StatusRoutineUser.delayed:
        return AppColor.warning;
      case StatusRoutineUser.absent:
        return AppColor.danger;
      case StatusRoutineUser.nd:
        return AppColor.danger;
    }
  }

  Color getTextContrastColor() {
    switch (this) {
      case StatusRoutineUser.constant:
        return AppColor.pantone7722C;
      case StatusRoutineUser.delayed:
        return Colors.white;
      case StatusRoutineUser.absent:
        return Colors.white;
      case StatusRoutineUser.nd:
        return Colors.white;
    }
  }

  String toStringPT() {
    switch (this) {
      case StatusRoutineUser.constant:
        return "2 check-ins";
      case StatusRoutineUser.delayed:
        return "1 check-in";
      case StatusRoutineUser.absent:
        return "Nenhum check-in";
      case StatusRoutineUser.nd:
        return "ND";
    }
  }
}
