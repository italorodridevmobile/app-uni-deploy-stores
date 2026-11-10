import 'dart:io';

import 'package:app_colabora_unimedjp/app/modules/utils/components/checkbox_app.component.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/select_component_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/classified_form.controller.dart';
import 'components/classified_photo.component.dart';

class ClassifiedFormPage extends GetView<ClassifiedFormController> {
  const ClassifiedFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: controller.isEditing ? 'Editar anúncio' : 'Novo anúncio',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            _notice(),
            const SizedBox(height: 20),
            InputTextAppComponent(
              labelText: 'Título',
              hintText: 'Ex.: Bicicleta aro 29',
              textEditingController: controller.titleCtrl,
              accentColor: AppColor.pantone348C,
              showConfirmation: false,
              showError: false,
              maxLength: 120,
            ),
            const SizedBox(height: 16),
            Obx(
              () => SelectAppComponent(
                primaryColor: AppColor.pantone348C,
                labelText: 'Categoria',
                initialValue: controller.category.value,
                menuItemData: controller.listController.categories
                    .map(
                      (c) => MenuItemData(
                        label: c.description ?? '',
                        value: c.code,
                      ),
                    )
                    .toList(),
                onChanged: (val) => controller.category.value = val,
              ),
            ),
            const SizedBox(height: 16),
            InputTextAppComponent(
              labelText: 'Contato (telefone particular)',
              hintText: '(83) 99999-9999',
              textEditingController: controller.contactCtrl,
              inputFormatters: [controller.phoneMask],
              textInputType: TextInputType.phone,
              accentColor: AppColor.pantone348C,
              showConfirmation: false,
              showError: false,
              maxLength: 15,
            ),
            TextAppComponent(
              value:
                  'Este número ficará visível para todos os colaboradores que virem o anúncio.',
              fontSize: 12,
              color: AppColor.neutral1,
            ),
            const SizedBox(height: 16),
            InputTextAppComponent(
              labelText: 'Descrição do anúncio',
              hintText: 'Não precisa colocar suas informações de contato',
              textEditingController: controller.descriptionCtrl,
              textInputType: TextInputType.multiline,
              accentColor: AppColor.pantone348C,
              showConfirmation: false,
              showError: false,
              minLines: 4,
              maxLines: 8,
              maxLength: 3000,
            ),
            const SizedBox(height: 20),
            _photos(context),
            const SizedBox(height: 20),
            _terms(),
            const SizedBox(height: 24),
            Obx(
              () => ButtonAppComponent(
                label: controller.isSaving.value
                    ? 'Enviando...'
                    : (controller.isEditing
                          ? 'Salvar e enviar para análise'
                          : 'Enviar para análise'),
                color: AppColor.pantone348C,
                textColor: Colors.white,
                onPressed: controller.isSaving.value ? null : controller.save,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _notice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColor.highlight8,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextAppComponent(
            value:
                'O funcionário da Unimed JP pode aproveitar este espaço para '
                'anunciar algum produto ou serviço que deseja comercializar. '
                'Basta preencher o formulário abaixo e pronto. Em pouco tempo '
                'seu anúncio estará disponível no app.',
            fontSize: 13,
            color: AppColor.pantone7722C,
            height: 1.4,
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.fact_check_outlined,
                size: 18,
                color: AppColor.pantone348C,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TextAppComponent(
                  value:
                      'Todo anúncio passa por uma análise antes de ser '
                      'publicado. Você acompanha o status na aba "Meus '
                      'anúncios" e, se ele for reprovado, verá o motivo e '
                      'poderá corrigi-lo.',
                  fontSize: 13,
                  color: AppColor.pantone7722C,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColor.pantone7722C,
              ),
              children: const [
                TextSpan(
                  text: 'Importante: ',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                TextSpan(
                  text:
                      'As comercializações não podem ser feitas dentro da '
                      'Unimed João Pessoa, que também não se responsabiliza '
                      'por qualquer transação realizada através desse serviço. '
                      'É proibido anunciar medicamentos, produtos sujeitos à '
                      'vigilância sanitária, itens ilegais ou serviços de saúde.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _photos(BuildContext context) {
    return Obx(() {
      final total = controller.totalPhotos;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextAppComponent(
            value:
                'Fotos do anúncio ($total/${ClassifiedFormController.maxPhotos})',
            fontSize: 15,
            fontWeight: FontWeight.w800,
            fontFamily: AppFont.UnimedSlab,
            color: AppColor.pantone348C,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final photo in controller.existingPhotos)
                _thumbnail(
                  child: ClassifiedPhotoComponent(url: photo.url),
                  onRemove: () => controller.removeExistingPhoto(photo),
                ),
              for (final File photo in controller.newPhotos)
                _thumbnail(
                  child: Image.file(photo, fit: BoxFit.cover),
                  onRemove: () => controller.removeNewPhoto(photo),
                ),
              if (total < ClassifiedFormController.maxPhotos)
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _chooseSource(context),
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColor.pantone348C),
                      color: AppColor.highlight8,
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_a_photo_outlined,
                          color: AppColor.pantone348C,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Adicionar',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColor.pantone348C,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
    });
  }

  Widget _thumbnail({required Widget child, required VoidCallback onRemove}) {
    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: child,
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: InkWell(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 16, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _chooseSource(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.photo_library_outlined,
                color: AppColor.pantone348C,
              ),
              title: const Text('Escolher da galeria'),
              onTap: () {
                Navigator.pop(sheetContext);
                controller.addPhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_camera_outlined,
                color: AppColor.pantone348C,
              ),
              title: const Text('Tirar foto'),
              onTap: () {
                Navigator.pop(sheetContext);
                controller.addPhoto(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _terms() {
    return Obx(
      () => InkWell(
        onTap: () => controller.acceptedTerms.toggle(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsetsGeometry.only(top: 22, right: 8),
              child: CheckboxAppComponent(
                initialValue: controller.acceptedTerms.value,
                iconColor: Colors.white,
                checkedBorderColor: AppColor.neutral2,
                checkedFillColor: AppColor.pantone348C,
                onChanged: (v) => controller.acceptedTerms.value = v ?? false,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextAppComponent(
                  value:
                      'Estou ciente de que as comercializações não podem ser '
                      'feitas dentro da Unimed João Pessoa, que também não se '
                      'responsabiliza por qualquer transação realizada através '
                      'deste serviço. Não anunciarei medicamentos, produtos '
                      'sujeitos à vigilância sanitária, itens ilegais ou '
                      'serviços de saúde, e estou ciente de que meu telefone '
                      'ficará visível no anúncio.',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColor.neutral1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
