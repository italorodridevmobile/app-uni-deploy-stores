import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/jobportal/desired_position.model.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/locked_feature_overlay.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/switch_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';
import 'components/skill_chip.component.dart';

class CareerInterestsPage extends GetView<JobPortalController> {
  const CareerInterestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Meus Interesses',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: controller.careerProfile,
        builder: (context, _, __) => LockedFeatureOverlayComponent(
          isLocked: !controller.isCareerProfileComplete,
          child: Obx(
            () => LoadingOverlay(
              progressIndicator: ProgressAppComponent(),
              isLoading: controller.isSavingInterests.value,
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextAppComponent(
                        value:
                            'Em quais áreas você gostaria de trabalhar futuramente?',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppFont.UnimedSlab,
                        color: AppColor.pantone7722C,
                      ),
                      const SizedBox(height: 10),
                      ValueListenableBuilder(
                        valueListenable: controller.interestAreaOptions,
                        builder: (context, List<String> areaOptions, __) {
                          return ValueListenableBuilder(
                            valueListenable: controller.selectedInterestAreas,
                            builder: (context, List<String> selected, __) {
                              return Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: areaOptions
                                    .map(
                                      (area) => SkillChipComponent(
                                        label: area,
                                        selected: selected.contains(area),
                                        onTap: () =>
                                            controller.toggleInterestArea(area),
                                      ),
                                    )
                                    .toList(),
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 28),
                      TextAppComponent(
                        value:
                            'Quais cargos você gostaria de ocupar futuramente?',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppFont.UnimedSlab,
                        color: AppColor.pantone7722C,
                      ),
                      const SizedBox(height: 10),
                      ValueListenableBuilder(
                        valueListenable: controller.desiredPositionOptions,
                        builder: (context, List<String> positionOptions, __) {
                          return ValueListenableBuilder(
                            valueListenable: controller.desiredPositions,
                            builder:
                                (context, List<DesiredPositionModel> list, __) {
                                  final selected = list
                                      .map((e) => e.titulo.toLowerCase())
                                      .toSet();
                                  return Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: positionOptions
                                        .map(
                                          (position) => SkillChipComponent(
                                            label: position,
                                            selected: selected.contains(
                                              position.toLowerCase(),
                                            ),
                                            onTap: () => controller
                                                .toggleDesiredPosition(
                                                  position,
                                                ),
                                          ),
                                        )
                                        .toList(),
                                  );
                                },
                          );
                        },
                      ),
                      const SizedBox(height: 28),
                      _buildSwitchTile(
                        title: 'Estou aberto a oportunidades internas',
                        notifier: controller.openToOpportunities,
                      ),
                      const SizedBox(height: 12),
                      _buildSwitchTile(
                        title:
                            'Desejo receber sugestões de vagas compatíveis com meu perfil',
                        notifier: controller.wantSuggestions,
                      ),
                      const SizedBox(height: 28),
                      TextAppComponent(
                        value:
                            'Onde você gostaria de chegar profissionalmente?',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppFont.UnimedSlab,
                        color: AppColor.pantone7722C,
                      ),
                      const SizedBox(height: 4),
                      TextAppComponent(
                        value:
                            'Esse campo ajuda o RH a compreender suas intenções profissionais.',
                        fontSize: 12,
                        color: AppColor.neutral1,
                      ),
                      const SizedBox(height: 10),
                      InputTextAppComponent(
                        labelText: 'Meus objetivos de carreira',
                        textEditingController: controller.editCareerGoalsCtrl,
                        minLines: 3,
                        maxLines: 5,
                        maxLength: 500,
                        accentColor: AppColor.pantone348C,
                        showConfirmation: false,
                        showError: false,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: Obx(
                          () => ButtonAppComponent(
                            label: 'Salvar interesses',
                            padding: const EdgeInsets.all(0),
                            onPressed: controller.isSavingInterests.value
                                ? null
                                : () async {
                                    final success = await controller
                                        .saveCareerInterests();
                                    if (success && Get.context != null) {
                                      await SnackbarAppComponent.show(
                                        Get.context!,
                                        text:
                                            'Seus interesses de carreira foram salvos.',
                                      );
                                    }
                                  },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required ValueNotifier<bool> notifier,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.neutral3),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextAppComponent(
              value: title,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColor.pantone7722C,
            ),
          ),
          const SizedBox(width: 12),
          ValueListenableBuilder(
            valueListenable: notifier,
            builder: (context, bool value, __) {
              return SwitchAppComponent(
                color: AppColor.pantone348C,
                initialValue: value,
                onChanged: (val) => notifier.value = val,
              );
            },
          ),
        ],
      ),
    );
  }
}
