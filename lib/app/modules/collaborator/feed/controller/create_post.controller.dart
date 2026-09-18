import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_stories_editor/flutter_stories_editor.dart';
import 'package:get/get.dart';

import '../../../../services/process_image.service.dart';

class CreatePostController extends GetxController {
  final EditorController editorController = EditorController();
  ValueNotifier<bool> isLoadingEvent = ValueNotifier(false);
  final ValueNotifier<File?> previewPhotoFile = ValueNotifier(null);
  final ValueNotifier<dynamic> photoBase64 = ValueNotifier(null);
  final ProcessImageService processImageService =
      Get.find<ProcessImageService>();

  Future<void> getPhotoFromCamera() async {
    isLoadingEvent.value = true;
    final result = await processImageService.getPhotoFromCamStory();

    if (result != null) {
      editorController.addCustomAsset(
        file: result,
        type: CustomAssetType.image,
      );
      isLoadingEvent.value = false;
    } else {
      isLoadingEvent.value = false;
    }
  }

  Future<void> getPhotoFromGallery() async {
    isLoadingEvent.value = true;
    final result = await processImageService.getPhotoFromGalleryStory();

    if (result != null) {
      editorController.addCustomAsset(
        file: result,
        type: CustomAssetType.image,
      );
      editorController.toggleFilter();
      editorController.addText();
      isLoadingEvent.value = false;
    } else {
      isLoadingEvent.value = false;
    }
  }
}
