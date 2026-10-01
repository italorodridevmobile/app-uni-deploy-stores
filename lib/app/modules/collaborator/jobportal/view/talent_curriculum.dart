import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/jobportal/talent.model.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';
import 'components/course_item_card.component.dart';
import 'components/education_item_card.component.dart';
import 'components/experience_item_card.component.dart';
import 'components/skill_chip.component.dart';

class TalentCurriculumPage extends GetView<JobPortalController> {
  const TalentCurriculumPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Currículo',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.errorTalentCurriculum.value) {
            return ErrorScreen(
              tryAgainFunction: controller.reloadTalentCurriculum,
            );
          }

          if (controller.isLoadingTalentCurriculum.value) {
            return const Center(child: ProgressAppComponent());
          }

          return ValueListenableBuilder(
            valueListenable: controller.selectedTalentCurriculum,
            builder: (context, TalentCurriculumModel? data, _) {
              if (data == null) return const SizedBox.shrink();
              return _buildContent(data);
            },
          );
        }),
      ),
    );
  }

  Widget _buildContent(TalentCurriculumModel data) {
    final perfil = data.perfil;
    final interesses = data.interesses;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      children: [
        TextAppComponent(
          value: data.nome ?? data.userId,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          fontFamily: AppFont.UnimedSlab,
          color: AppColor.pantone348C,
        ),
        if ((data.cargoAtual ?? '').isNotEmpty)
          TextAppComponent(
            value: data.cargoAtual!,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColor.pantone7722C,
          ),
        if ((data.setorAtual ?? '').isNotEmpty)
          TextAppComponent(
            value: data.setorAtual!,
            fontSize: 13,
            color: AppColor.neutral1,
          ),
        ..._buildContacts(data),

        if ((perfil?.resumoProfissional ?? '').isNotEmpty) ...[
          _buildSectionTitle('Resumo profissional'),
          TextAppComponent(
            value: perfil!.resumoProfissional!,
            fontSize: 13,
            color: AppColor.neutral1,
          ),
        ],

        if (interesses != null &&
            (interesses.areasInteresse.isNotEmpty ||
                interesses.cargosDesejados.isNotEmpty ||
                (interesses.objetivosCarreira ?? '').isNotEmpty)) ...[
          _buildSectionTitle('Interesses de carreira'),
          if ((interesses.objetivosCarreira ?? '').isNotEmpty) ...[
            TextAppComponent(
              value: interesses.objetivosCarreira!,
              fontSize: 13,
              color: AppColor.neutral1,
            ),
            const SizedBox(height: 10),
          ],
          if (interesses.areasInteresse.isNotEmpty) ...[
            _buildLabel('Áreas de interesse'),
            _buildChips(interesses.areasInteresse),
            const SizedBox(height: 10),
          ],
          if (interesses.cargosDesejados.isNotEmpty) ...[
            _buildLabel('Cargos desejados'),
            _buildChips(
              interesses.cargosDesejados.map((e) => e.titulo).toList(),
            ),
          ],
        ],

        if (perfil != null && perfil.experiencias.isNotEmpty) ...[
          _buildSectionTitle('Experiências'),
          ...perfil.experiencias.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ExperienceItemCardComponent(data: e),
            ),
          ),
        ],

        if (perfil != null && perfil.formacoes.isNotEmpty) ...[
          _buildSectionTitle('Formação acadêmica'),
          ...perfil.formacoes.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: EducationItemCardComponent(data: e),
            ),
          ),
        ],

        if (perfil != null && perfil.cursos.isNotEmpty) ...[
          _buildSectionTitle('Cursos e certificações'),
          ...perfil.cursos.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CourseItemCardComponent(data: e),
            ),
          ),
        ],

        if (perfil != null && perfil.competencias.isNotEmpty) ...[
          _buildSectionTitle('Competências'),
          _buildChips(
            perfil.competencias
                .map(
                  (e) => e.nivel != null
                      ? '${e.nome} • ${e.nivel!.label}'
                      : e.nome,
                )
                .toList(),
          ),
        ],

        if (perfil != null && perfil.idiomas.isNotEmpty) ...[
          _buildSectionTitle('Idiomas'),
          _buildChips(
            perfil.idiomas
                .map((e) => '${e.idioma} • ${e.nivel.label}')
                .toList(),
          ),
        ],

        if (perfil == null)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: TextAppComponent(
              value:
                  'Este colaborador ainda não preencheu o currículo interno.',
              fontSize: 13,
              color: AppColor.neutral1,
            ),
          ),
      ],
    );
  }

  List<Widget> _buildContacts(TalentCurriculumModel data) {
    final perfil = data.perfil;
    if (perfil == null) return [];

    final cidade = [
      perfil.cidade,
      perfil.estado,
    ].whereType<String>().where((e) => e.isNotEmpty).join(' - ');
    final contatos = <(IconData, String?)>[
      (Icons.phone_outlined, perfil.telefone),
      (Icons.location_on_outlined, cidade),
      (Icons.link, perfil.linkedin),
      (Icons.link, perfil.portfolio),
      (Icons.code, perfil.github),
      (Icons.link, perfil.outrosLinks),
    ].where((e) => (e.$2 ?? '').isNotEmpty).toList();

    if (contatos.isEmpty) return [];

    return [
      const SizedBox(height: 12),
      ...contatos.map(
        (e) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              Icon(e.$1, size: 16, color: AppColor.pantone348C),
              const SizedBox(width: 6),
              Expanded(
                child: TextAppComponent(
                  value: e.$2!,
                  fontSize: 13,
                  color: AppColor.neutral1,
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildSectionTitle(String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: TextAppComponent(
        value: value,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        fontFamily: AppFont.UnimedSlab,
        color: AppColor.pantone7722C,
      ),
    );
  }

  Widget _buildLabel(String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: TextAppComponent(
        value: value,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: AppColor.neutral1,
      ),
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
