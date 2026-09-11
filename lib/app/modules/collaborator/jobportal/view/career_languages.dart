import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../data/models/jobportal/career_profile.model.dart';
import '../../../../data/models/jobportal/language.model.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/select_component_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';
import '../enums/language_level.enum.dart';

class CareerLanguagesPage extends GetView<JobPortalController> {
  const CareerLanguagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Idiomas',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: Obx(() => LoadingOverlay(
        progressIndicator: ProgressAppComponent(),
        isLoading: controller.isSavingLanguage.value,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      flex: 3,
                      child: InputTextAppComponent(
                        labelText: 'Idioma',
                        textEditingController: controller.editIdiomaCtrl,
                        accentColor: AppColor.pantone348C,
                        showConfirmation: false,
                        showError: false,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: ValueListenableBuilder(
                        valueListenable: controller.idiomaNivel,
                        builder: (context, LanguageLevelEnum nivel, __) {
                          return SelectAppComponent(
                            primaryColor: AppColor.pantone348C,
                            labelText: 'Nível',
                            initialValue: nivel,
                            menuItemData: LanguageLevelEnum.values
                                .map(
                                  (e) => MenuItemData(label: e.label, value: e),
                                )
                                .toList(),
                            onChanged: (val) =>
                                controller.idiomaNivel.value = val,
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: Obx(
                    () => OutlinedButton.icon(
                      onPressed: controller.isSavingLanguage.value
                          ? null
                          : controller.addLanguage,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColor.pantone348C,
                        side: BorderSide(color: AppColor.pantone348C),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Adicionar idioma'),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ValueListenableBuilder(
                  valueListenable: controller.careerProfile,
                  builder: (context, CareerProfileModel? profile, __) {
                    final list = profile?.idiomas ?? <LanguageModel>[];

                    if (list.isEmpty) {
                      return InfoListClearAppComponent(
                        message: 'Você ainda não adicionou idiomas.',
                      );
                    }

                    return Column(
                      children: list
                          .map(
                            (item) => Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColor.neutral3),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        TextAppComponent(
                                          value: item.idioma,
                                          fontWeight: FontWeight.w700,
                                          color: AppColor.pantone7722C,
                                          fontSize: 14,
                                        ),
                                        TextAppComponent(
                                          value: item.nivel.label,
                                          fontSize: 12,
                                          color: AppColor.pantone348C,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Obx(
                                    () => IconButton(
                                      onPressed:
                                          controller.isSavingLanguage.value
                                          ? null
                                          : () => controller.removeLanguage(
                                              item.id,
                                            ),
                                      icon: Icon(
                                        Icons.delete_outline,
                                        color: AppColor.danger,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      )),
    );
  }
}
