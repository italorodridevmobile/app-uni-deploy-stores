import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/jobportal/talent.model.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';
import 'components/skill_chip.component.dart';

/// Visão do coordenador: colaboradores (abertos a oportunidades internas)
/// que registraram interesse na área do seu setor. Equivalente mobile da tela
/// "Interesses de Carreira" do painel admin, restrita à área do coordenador.
class CoordinatorTalentsPage extends GetView<JobPortalController> {
  const CoordinatorTalentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Banco de talentos da minha área',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColor.primary,
          onRefresh: controller.loadCoordinatorTalents,
          child: Obx(() {
            final hasError = controller.errorCoordinatorTalents.value;
            final isLoading = controller.isLoadingCoordinatorTalents.value;

            if (!controller.isCoordinator) {
              return ListView(
                children: [
                  const SizedBox(height: 60),
                  InfoListClearAppComponent(
                    message: 'Esta área é exclusiva para coordenadores.',
                  ),
                ],
              );
            }

            if (hasError) {
              return ListView(
                children: [
                  SizedBox(
                    height: 400,
                    child: ErrorScreen(
                      tryAgainFunction: controller.loadCoordinatorTalents,
                    ),
                  ),
                ],
              );
            }

            if (isLoading) {
              return const Center(child: ProgressAppComponent());
            }

            return ValueListenableBuilder(
              valueListenable: controller.coordinatorTalents,
              builder: (context, _, __) => ValueListenableBuilder(
                valueListenable: controller.selectedCoordinatorArea,
                builder: (context, _, __) => _buildContent(),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final areas = controller.coordinatorAreas;
    final talents = controller.visibleCoordinatorTalents;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        TextAppComponent(
          value: controller.coordinatorSector,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          fontFamily: AppFont.UnimedSlab,
          color: AppColor.pantone348C,
        ),
        const SizedBox(height: 4),
        TextAppComponent(
          value:
              'Colaboradores abertos a oportunidades internas que demonstraram interesse na sua área.',
          fontSize: 13,
          color: AppColor.neutral1,
        ),
        const SizedBox(height: 16),
        if (areas.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: InfoListClearAppComponent(
              message:
                  'Nenhum colaborador registrou interesse na sua área ainda.',
            ),
          )
        else ...[
          if (areas.length > 1) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SkillChipComponent(
                  label: 'Todas',
                  selected: controller.selectedCoordinatorArea.value == null,
                  onTap: () => controller.selectCoordinatorArea(null),
                ),
                ...areas.map(
                  (area) => SkillChipComponent(
                    label:
                        '$area (${controller.coordinatorTalentsCount(area)})',
                    selected: controller.selectedCoordinatorArea.value == area,
                    onTap: () => controller.selectCoordinatorArea(area),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          TextAppComponent(
            value:
                '${talents.length} interessado${talents.length == 1 ? '' : 's'}',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColor.pantone7722C,
          ),
          const SizedBox(height: 12),
          if (talents.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: InfoListClearAppComponent(
                message:
                    'Nenhum colaborador aberto a oportunidades nesta área no momento.',
              ),
            )
          else
            ...talents.map(
              (talent) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildTalentCard(talent),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildTalentCard(TalentModel talent) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        controller.loadTalentCurriculum(talent.userId);
        Get.toNamed(RoutesApp.JOBPORTAL_TALENT_CURRICULUM);
      },
      child: _buildTalentCardContent(talent),
    );
  }

  Widget _buildTalentCardContent(TalentModel talent) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.neutral3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextAppComponent(
                  value: talent.nome ?? talent.userId,
                  fontWeight: FontWeight.w800,
                  fontFamily: AppFont.UnimedSlab,
                  color: AppColor.pantone7722C,
                  fontSize: 15,
                ),
              ),
              Icon(Icons.chevron_right, color: AppColor.neutral1),
            ],
          ),
          if ((talent.cargoAtual ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            TextAppComponent(
              value: talent.cargoAtual!,
              fontSize: 12,
              color: AppColor.pantone348C,
              fontWeight: FontWeight.w600,
            ),
          ],
          if ((talent.setorAtual ?? '').isNotEmpty) ...[
            const SizedBox(height: 2),
            TextAppComponent(
              value: talent.setorAtual!,
              fontSize: 12,
              color: AppColor.neutral1,
            ),
          ],
          if (talent.cargosDesejados.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildLabel('Cargos desejados'),
            const SizedBox(height: 6),
            _buildChips(talent.cargosDesejados),
          ],
          if (talent.competencias.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildLabel('Competências'),
            const SizedBox(height: 6),
            _buildChips(talent.competencias),
          ],
        ],
      ),
    );
  }

  Widget _buildLabel(String value) {
    return TextAppComponent(
      value: value,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: AppColor.neutral1,
    );
  }

  Widget _buildChips(List<String> values) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: values.map((e) => SkillChipComponent(label: e)).toList(),
    );
  }
}
