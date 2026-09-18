import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/jobportal/job_details.model.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/locked_feature_overlay.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../../../utils/extensions/date_time_extensions.dart';
import '../controller/jobportal.controller.dart';

class JobDetailsPage extends GetView<JobPortalController> {
  const JobDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Detalhes da vaga',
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
          child: SafeArea(
            child: Obx(() {
              if (controller.errorJobDetails.value) {
                return ErrorScreen(
                  tryAgainFunction: () {
                    final job = controller.selectedJobDetails.value?.job;
                    if (job?.id != null) controller.loadJobDetails(job!.id!);
                  },
                  showButtonBack: true,
                );
              }

              if (controller.isLoadingJobDetails.value) {
                return const Center(child: ProgressAppComponent());
              }

              return ValueListenableBuilder(
                valueListenable: controller.selectedJobDetails,
                builder: (context, JobDetailsModel? details, __) {
                  if (details == null) return const SizedBox.shrink();
                  return _buildContent(details);
                },
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(JobDetailsModel details) {
    final job = details.job;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextAppComponent(
                  value: job.cargo ?? '',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  fontFamily: AppFont.UnimedSlab,
                  color: AppColor.pantone7722C,
                ),
                const SizedBox(height: 4),
                TextAppComponent(
                  value: '${job.area ?? ''} • ${job.setor ?? ''}',
                  fontSize: 14,
                  color: AppColor.pantone348C,
                  fontWeight: FontWeight.w600,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _infoChip(Icons.apartment_outlined, job.unidade ?? ''),
                    _infoChip(Icons.place_outlined, job.local ?? ''),
                    _infoChip(
                      Icons.badge_outlined,
                      job.modalidade?.label ?? '',
                    ),
                    _infoChip(Icons.work_outline, job.tipoVaga?.label ?? ''),
                    if (details.jornada != null)
                      _infoChip(Icons.schedule_outlined, details.jornada!),
                  ],
                ),
                const SizedBox(height: 20),
                _buildDatesRow(job.dataPublicacao, job.prazoCandidatura),
                const SizedBox(height: 20),
                _section('Descrição da vaga', details.descricaoCompleta),
                _sectionList('Responsabilidades', details.responsabilidades),
                _sectionList(
                  'Requisitos obrigatórios',
                  details.requisitosObrigatorios,
                ),
                _sectionList(
                  'Requisitos desejáveis',
                  details.requisitosDesejaveis,
                ),
                _section('Formação necessária', details.formacaoNecessaria),
                _sectionList(
                  'Competências desejadas',
                  details.competenciasDesejadas,
                ),
                _section(
                  'Informações adicionais',
                  details.informacoesAdicionais,
                ),
              ],
            ),
          ),
        ),
        _buildActions(job.id, job.area ?? '', job.aberta),
      ],
    );
  }

  Widget _buildDatesRow(String? publicacao, String? prazo) {
    final published = publicacao != null ? DateTime.tryParse(publicacao) : null;
    final deadline = prazo != null ? DateTime.tryParse(prazo) : null;

    return Row(
      children: [
        if (published != null)
          Expanded(child: _dateTile('Publicada em', published.formatDatePT())),
        if (deadline != null)
          Expanded(
            child: _dateTile('Prazo para candidatura', deadline.formatDatePT()),
          ),
      ],
    );
  }

  Widget _dateTile(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.highlight6.withAlpha(60),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextAppComponent(
            value: label,
            fontSize: 11,
            color: AppColor.neutral1,
          ),
          TextAppComponent(
            value: value,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColor.pantone7722C,
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColor.neutral3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColor.pantone348C),
          const SizedBox(width: 4),
          TextAppComponent(
            value: label,
            fontSize: 11,
            color: AppColor.pantone7722C,
            fontWeight: FontWeight.w600,
          ),
        ],
      ),
    );
  }

  Widget _section(String title, String? content) {
    if (content == null || content.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextAppComponent(
            value: title,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            fontFamily: AppFont.UnimedSlab,
            color: AppColor.pantone348C,
          ),
          const SizedBox(height: 6),
          TextAppComponent(
            value: content,
            fontSize: 13,
            color: AppColor.neutral1,
          ),
        ],
      ),
    );
  }

  Widget _sectionList(String title, List<String> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextAppComponent(
            value: title,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            fontFamily: AppFont.UnimedSlab,
            color: AppColor.pantone348C,
          ),
          const SizedBox(height: 6),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextAppComponent(
                    value: '•  ',
                    fontSize: 13,
                    color: AppColor.pantone348C,
                  ),
                  Expanded(
                    child: TextAppComponent(
                      value: item,
                      fontSize: 13,
                      color: AppColor.neutral1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(String? jobId, String area, bool aberta) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColor.neutral3)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (aberta) ...[
              ValueListenableBuilder(
                valueListenable: controller.applications,
                builder: (context, __, ___) {
                  final applied = controller.isJobApplied(jobId);
                  return SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ButtonAppComponent(
                      label: applied ? 'Candidatura enviada' : 'Candidatar-se',
                      padding: const EdgeInsets.all(0),
                      onPressed: applied || jobId == null
                          ? null
                          : () => controller.applyForJob(jobId),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
            ValueListenableBuilder(
              valueListenable: controller.futureOpportunities,
              builder: (context, __, ___) {
                final interested = controller.hasInterestInArea(area);
                return SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ButtonOutlineAppComponent(
                    label: interested
                        ? 'Interesse registrado em $area'
                        : 'Tenho interesse nessa área',
                    padding: const EdgeInsets.all(0),
                    onPressed: interested
                        ? () {}
                        : () => controller.expressInterestInCareerArea(area),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            ValueListenableBuilder(
              valueListenable: controller.futureOpportunities,
              builder: (context, __, ___) {
                final interested = controller.hasInterestInJob(jobId);
                return SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ButtonOutlineAppComponent(
                    label: interested
                        ? 'Você quer oportunidades como esta'
                        : 'Quero receber oportunidades como esta',
                    padding: const EdgeInsets.all(0),
                    onPressed: interested || jobId == null
                        ? () {}
                        : () => controller.expressInterestInJob(jobId),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
