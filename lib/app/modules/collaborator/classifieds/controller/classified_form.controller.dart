import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../../../data/models/collaborator/classified.model.dart';
import '../../../../data/repository/collaborator/classifieds.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import 'classifieds.controller.dart';

class ClassifiedFormController extends GetxController {
  static const int maxPhotos = 5;

  final ClassifiedsRepository repo = ClassifiedsRepository();
  final ClassifiedsController listController = Get.find<ClassifiedsController>();

  final TextEditingController titleCtrl = TextEditingController();
  final TextEditingController contactCtrl = TextEditingController();
  final TextEditingController descriptionCtrl = TextEditingController();
  final MaskTextInputFormatter phoneMask = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {'#': RegExp(r'[0-9]')},
  );

  ClassifiedModel? editing;
  final RxnString category = RxnString();
  final RxBool acceptedTerms = false.obs;
  final RxBool isSaving = false.obs;

  /// Fotos já salvas que continuam no anúncio (só na edição).
  final RxList<ClassifiedPhotoModel> existingPhotos =
      <ClassifiedPhotoModel>[].obs;
  final RxList<File> newPhotos = <File>[].obs;

  bool get isEditing => editing != null;
  int get totalPhotos => existingPhotos.length + newPhotos.length;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is ClassifiedModel) {
      editing = args;
      titleCtrl.text = args.title ?? '';
      contactCtrl.text = phoneMask.maskText(args.contact ?? '');
      descriptionCtrl.text = args.description ?? '';
      category.value = args.category;
      existingPhotos.value = List.of(args.photos);
    }
  }

  @override
  void onClose() {
    titleCtrl.dispose();
    contactCtrl.dispose();
    descriptionCtrl.dispose();
    super.onClose();
  }

  Future<void> addPhoto(ImageSource source) async {
    final remaining = maxPhotos - totalPhotos;
    if (remaining <= 0) {
      _snack('O anúncio pode ter no máximo $maxPhotos fotos.');
      return;
    }

    final picker = ImagePicker();
    // Reduz no aparelho para não estourar o limite de 5MB por foto do backend.
    if (source == ImageSource.gallery) {
      final files = await picker.pickMultiImage(
        imageQuality: 80,
        maxWidth: 1600,
        maxHeight: 1600,
        limit: remaining > 1 ? remaining : null,
      );
      newPhotos.addAll(files.take(remaining).map((f) => File(f.path)));
      if (files.length > remaining) {
        _snack(
          'Somente $remaining foto(s) foram adicionadas (máximo $maxPhotos).',
        );
      }
    } else {
      final file = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (file != null) newPhotos.add(File(file.path));
    }
  }

  void removeExistingPhoto(ClassifiedPhotoModel photo) =>
      existingPhotos.remove(photo);

  void removeNewPhoto(File photo) => newPhotos.remove(photo);

  String? _validate() {
    if (titleCtrl.text.trim().isEmpty) return 'Informe o título do anúncio.';
    if (category.value == null) return 'Selecione uma categoria.';
    final digits = contactCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10 || digits.length > 11) {
      return 'Informe seu telefone particular com DDD.';
    }
    if (descriptionCtrl.text.trim().isEmpty) {
      return 'Informe a descrição do anúncio.';
    }
    if (!acceptedTerms.value) {
      return 'É necessário aceitar os termos para anunciar.';
    }
    return null;
  }

  Future<void> save() async {
    if (isSaving.value) return;
    final error = _validate();
    if (error != null) {
      _snack(error);
      return;
    }

    isSaving.value = true;
    try {
      final Response res = await repo.saveClassified(
        id: editing?.id,
        data: {
          'titulo': titleCtrl.text.trim(),
          'categoria': category.value,
          'contato': contactCtrl.text.replaceAll(RegExp(r'\D'), ''),
          'descricao': descriptionCtrl.text.trim(),
          'aceiteTermos': acceptedTerms.value,
          'fotosManter': existingPhotos.map((f) => f.id).toList(),
        },
        photos: newPhotos,
      );
      await AuthStatusCode.getStatus(
        res,
        (_) => Get.back(result: true),
        (e) => _snack('$e'),
      );
    } catch (e) {
      _snack('Não foi possível salvar o anúncio. Tente novamente.');
    } finally {
      isSaving.value = false;
    }
  }

  void _snack(String text) {
    SnackbarAppComponent.show(Get.context!, text: text);
  }
}
