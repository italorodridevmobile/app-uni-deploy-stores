import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/jobportal/career_profile.model.dart';
import '../../../../data/models/jobportal/skill.model.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';
import 'components/skill_chip.component.dart';

class CareerSkillsPage extends GetView<JobPortalController> {
  const CareerSkillsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Minhas Competências',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: Obx(() => LoadingOverlay(
        progressIndicator: ProgressAppComponent(),
        isLoading: controller.isSavingSkill.value,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextAppComponent(
                  value:
                      'Adicione competências técnicas e comportamentais, como Enfermagem, Excel, Liderança ou Gestão de equipes.',
                  fontSize: 13,
                  color: AppColor.neutral1,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: InputTextAppComponent(
                        hintText: 'Digite uma competência',
                        textEditingController: controller.editSkillCtrl,
                        accentColor: AppColor.pantone348C,
                        showConfirmation: false,
                        showError: false,
                        onSubmitted: controller.addSkill,
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () =>
                          controller.addSkill(controller.editSkillCtrl.text),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColor.pantone348C,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextAppComponent(
                  value: 'Sugestões',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppFont.UnimedSlab,
                  color: AppColor.pantone7722C,
                ),
                const SizedBox(height: 10),
                AnimatedBuilder(
                  animation: Listenable.merge([
                    controller.careerProfile,
                    controller.skillOptions,
                  ]),
                  builder: (context, __) {
                    final profile = controller.careerProfile.value;
                    final existing = (profile?.competencias ?? <SkillModel>[])
                        .map((e) => e.nome.toLowerCase())
                        .toSet();

                    final suggestions = controller.competenciasSugeridas
                        .where((e) => !existing.contains(e.toLowerCase()))
                        .toList();

                    if (suggestions.isEmpty) return const SizedBox.shrink();

                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: suggestions
                          .map(
                            (e) => SkillChipComponent(
                              label: e,
                              onTap: () => controller.addSkill(e),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
                const SizedBox(height: 24),
                TextAppComponent(
                  value: 'Suas competências',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppFont.UnimedSlab,
                  color: AppColor.pantone7722C,
                ),
                const SizedBox(height: 10),
                ValueListenableBuilder(
                  valueListenable: controller.careerProfile,
                  builder: (context, CareerProfileModel? profile, __) {
                    final list = profile?.competencias ?? <SkillModel>[];

                    if (list.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: InfoListClearAppComponent(
                          message: 'Você ainda não adicionou competências.',
                        ),
                      );
                    }

                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: list
                          .map(
                            (e) => SkillChipComponent(
                              label: e.nome,
                              selected: true,
                              onRemove: () => controller.removeSkill(e.id),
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
