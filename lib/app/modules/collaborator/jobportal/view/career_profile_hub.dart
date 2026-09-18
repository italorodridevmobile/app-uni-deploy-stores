import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/jobportal/career_profile.model.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';
import 'components/section_progress_tile.component.dart';

class CareerProfileHubPage extends GetView<JobPortalController> {
  const CareerProfileHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Meu Perfil Profissional',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoadingCareerProfile.value) {
            return const Center(child: ProgressAppComponent());
          }

            return ValueListenableBuilder(
              valueListenable: controller.careerProfile,
              builder: (context, CareerProfileModel? profile, __) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextAppComponent(
                        value:
                            'Este é o seu currículo interno permanente. Preencha uma vez e utilize em todas as suas candidaturas.',
                        fontSize: 13,
                        color: AppColor.neutral1,
                      ),
                      const SizedBox(height: 16),
                      _buildProgressBar(controller.profileCompletionPercentage),
                      const SizedBox(height: 20),
                      SectionProgressTileComponent(
                        icon: Icons.person_outline,
                        title: 'Dados pessoais e resumo profissional',
                        subtitle: 'Contato, links e um resumo sobre você',
                        filled: profile?.hasPersonalDataFilled ?? false,
                        onTap: () => Get.toNamed(
                          RoutesApp.JOBPORTAL_PROFILE_PERSONAL_FORM,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SectionProgressTileComponent(
                        icon: Icons.work_history_outlined,
                        title: 'Experiência profissional',
                        subtitle:
                            '${profile?.experiencias.length ?? 0} experiência(s) cadastrada(s)',
                        filled: (profile?.experiencias.isNotEmpty ?? false),
                        onTap: () {
                          if (!controller.ensureCareerProfileCompleted()) {
                            return;
                          }
                          Get.toNamed(RoutesApp.JOBPORTAL_EXPERIENCE_LIST);
                        },
                      ),
                      const SizedBox(height: 10),
                      SectionProgressTileComponent(
                        icon: Icons.school_outlined,
                        title: 'Formação acadêmica',
                        subtitle:
                            '${profile?.formacoes.length ?? 0} formação(ões) cadastrada(s)',
                        filled: (profile?.formacoes.isNotEmpty ?? false),
                        onTap: () {
                          if (!controller.ensureCareerProfileCompleted()) {
                            return;
                          }
                          Get.toNamed(RoutesApp.JOBPORTAL_EDUCATION_LIST);
                        },
                      ),
                      const SizedBox(height: 10),
                      SectionProgressTileComponent(
                        icon: Icons.workspace_premium_outlined,
                        title: 'Cursos e certificações',
                        subtitle:
                            '${profile?.cursos.length ?? 0} curso(s) cadastrado(s)',
                        filled: (profile?.cursos.isNotEmpty ?? false),
                        onTap: () {
                          if (!controller.ensureCareerProfileCompleted()) {
                            return;
                          }
                          Get.toNamed(RoutesApp.JOBPORTAL_COURSES_LIST);
                        },
                      ),
                      const SizedBox(height: 10),
                      SectionProgressTileComponent(
                        icon: Icons.psychology_outlined,
                        title: 'Minhas Competências',
                        subtitle:
                            '${profile?.competencias.length ?? 0} competência(s) adicionada(s)',
                        filled: (profile?.competencias.isNotEmpty ?? false),
                        onTap: () {
                          if (!controller.ensureCareerProfileCompleted()) {
                            return;
                          }
                          Get.toNamed(RoutesApp.JOBPORTAL_SKILLS);
                        },
                      ),
                      const SizedBox(height: 10),
                      SectionProgressTileComponent(
                        icon: Icons.language_outlined,
                        title: 'Idiomas',
                        subtitle:
                            '${profile?.idiomas.length ?? 0} idioma(s) cadastrado(s)',
                        filled: (profile?.idiomas.isNotEmpty ?? false),
                        onTap: () {
                          if (!controller.ensureCareerProfileCompleted()) {
                            return;
                          }
                          Get.toNamed(RoutesApp.JOBPORTAL_LANGUAGES);
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          }),
        ),
      );
  }

  Widget _buildProgressBar(int percentage) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextAppComponent(
              value: 'Perfil preenchido',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColor.pantone7722C,
            ),
            TextAppComponent(
              value: '$percentage%',
              fontSize: 13,
              fontWeight: FontWeight.w800,
              fontFamily: AppFont.UnimedSlab,
              color: AppColor.pantone348C,
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: percentage / 100,
            minHeight: 10,
            backgroundColor: AppColor.neutral3,
            color: AppColor.pantone382C,
          ),
        ),
      ],
    );
  }
}
