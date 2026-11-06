import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:lottie/lottie.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';
import 'components/section_progress_tile.component.dart';
import 'components/solides_webview_page.dart';
import 'components/summary_stat_card.component.dart';

class JobPortalHomePage extends GetView<JobPortalController> {
  const JobPortalHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Minha Carreira',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: Obx(
        () => LoadingOverlay(
          progressIndicator: ProgressAppComponent(),
          isLoading: controller.isLoadingCareerProfile.value,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LottieBuilder.asset(
                    'assets/animations/profissional_anim.json',
                    width: 350,
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                    child: TextAppComponent(
                      value: 'Sua jornada profissional na Unimed JP',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      fontFamily: AppFont.UnimedSlab,
                      color: AppColor.pantone348C,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextAppComponent(
                      value:
                          'Mantenha seu perfil atualizado para que os coordenadores possam identificar futuras oportunidades para você.',
                      fontSize: 13,
                      color: AppColor.neutral1,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildStats(),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextAppComponent(
                          value: 'Explorar',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppFont.UnimedSlab,
                          color: AppColor.pantone7722C,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(height: 10),
                        SizedBox(height: 20),
                        SectionProgressTileComponent(
                          icon: Icons.work_outline,
                          title: 'Vagas solides',
                          subtitle: 'Oportunidades do solides da Unimed JP',
                          filled: false,
                          onTap: () {
                            toPageSolides(context);
                          },
                        ),
                        const SizedBox(height: 10),
                        SectionProgressTileComponent(
                          icon: Icons.work_outline,
                          title: 'Vagas internas',
                          subtitle: 'Veja todas as oportunidades abertas',
                          filled: false,
                          onTap: () => Get.toNamed(RoutesApp.JOBPORTAL_JOBS),
                        ),
                        const SizedBox(height: 10),
                        SectionProgressTileComponent(
                          icon: Icons.auto_awesome_outlined,
                          title: 'Vagas para você',
                          subtitle: 'Recomendadas com base no seu perfil',
                          filled: false,
                          onTap: () =>
                              Get.toNamed(RoutesApp.JOBPORTAL_RECOMMENDED),
                        ),
                        const SizedBox(height: 20),
                        TextAppComponent(
                          value: 'Meu desenvolvimento',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppFont.UnimedSlab,
                          color: AppColor.pantone7722C,
                        ),
                        const SizedBox(height: 12),
                        ValueListenableBuilder(
                          valueListenable: controller.careerProfile,
                          builder: (context, _, __) {
                            return SectionProgressTileComponent(
                              icon: Icons.badge_outlined,
                              title: 'Meu Perfil Profissional',
                              subtitle:
                                  'Currículo interno preenchido em ${controller.profileCompletionPercentage}%',
                              filled:
                                  controller.profileCompletionPercentage == 100,
                              onTap: () =>
                                  Get.toNamed(RoutesApp.JOBPORTAL_PROFILE),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        SectionProgressTileComponent(
                          icon: Icons.explore_outlined,
                          title: 'Meus Interesses de Carreira',
                          subtitle: 'Áreas e cargos que você deseja no futuro',
                          filled: false,
                          onTap: () =>
                              Get.toNamed(RoutesApp.JOBPORTAL_INTERESTS),
                        ),
                        const SizedBox(height: 20),
                        TextAppComponent(
                          value: 'Meu processo seletivo',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppFont.UnimedSlab,
                          color: AppColor.pantone7722C,
                        ),
                        const SizedBox(height: 12),
                        SectionProgressTileComponent(
                          icon: Icons.assignment_turned_in_outlined,
                          title: 'Minhas Candidaturas',
                          subtitle: 'Acompanhe o status das suas candidaturas',
                          filled: false,
                          onTap: () =>
                              Get.toNamed(RoutesApp.JOBPORTAL_APPLICATIONS),
                        ),
                        const SizedBox(height: 10),
                        SectionProgressTileComponent(
                          icon: Icons.star_border_outlined,
                          title: 'Banco de oportunidades futuras',
                          subtitle:
                              'Áreas e vagas que despertaram seu interesse',
                          filled: false,
                          onTap: () => Get.toNamed(
                            RoutesApp.JOBPORTAL_FUTURE_OPPORTUNITIES,
                          ),
                        ),
                        ValueListenableBuilder(
                          valueListenable: controller.coordinatorTalents,
                          builder: (context, _, __) {
                            if (!controller.isCoordinator) {
                              return const SizedBox.shrink();
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 20),
                                TextAppComponent(
                                  value: 'Coordenação',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: AppFont.UnimedSlab,
                                  color: AppColor.pantone7722C,
                                ),
                                const SizedBox(height: 12),
                                SectionProgressTileComponent(
                                  icon: Icons.groups_outlined,
                                  title: 'Meu banco de talentos',
                                  subtitle:
                                      'Colaboradores interessados na sua área',
                                  filled: false,
                                  onTap: () => Get.toNamed(
                                    RoutesApp.JOBPORTAL_COORDINATOR_TALENTS,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  toPageSolides(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SolidesWebViewPage()),
    );
  }

  Widget _buildStats() {
    return SizedBox(
      height: 125,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          ValueListenableBuilder(
            valueListenable: controller.jobs,
            builder: (context, _, __) => SummaryStatCardComponent(
              icon: Icons.work_outline,
              value: controller.openJobsCount.toString(),
              label: 'Vagas abertas',
              onTap: () => Get.toNamed(RoutesApp.JOBPORTAL_JOBS),
            ),
          ),
          const SizedBox(width: 12),
          ValueListenableBuilder(
            valueListenable: controller.recommendedJobs,
            builder: (context, _, __) => SummaryStatCardComponent(
              icon: Icons.auto_awesome_outlined,
              value: controller.compatibleJobsCount.toString(),
              label: 'Compatíveis com você',
              onTap: () => Get.toNamed(RoutesApp.JOBPORTAL_RECOMMENDED),
            ),
          ),
          const SizedBox(width: 12),
          ValueListenableBuilder(
            valueListenable: controller.applications,
            builder: (context, _, __) => SummaryStatCardComponent(
              icon: Icons.assignment_turned_in_outlined,
              value: controller.applicationsInProgressCount.toString(),
              label: 'Candidaturas em andamento',
              onTap: () => Get.toNamed(RoutesApp.JOBPORTAL_APPLICATIONS),
            ),
          ),
          const SizedBox(width: 12),
          ValueListenableBuilder(
            valueListenable: controller.careerProfile,
            builder: (context, _, __) => SummaryStatCardComponent(
              icon: Icons.badge_outlined,
              value: '${controller.profileCompletionPercentage}%',
              label: 'Perfil profissional preenchido',
              onTap: () => Get.toNamed(RoutesApp.JOBPORTAL_PROFILE),
            ),
          ),
        ],
      ),
    );
  }
}
