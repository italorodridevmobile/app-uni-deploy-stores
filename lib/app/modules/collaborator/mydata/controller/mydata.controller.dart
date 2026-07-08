import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MyDataController extends GetxController {
  OverlayEntry? overlayEntry;

  closeModals() {
    if (overlayEntry?.mounted ?? false) {
      overlayEntry!.remove();
    }
  }
}
