import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:rive/rive.dart' show RiveAnimation;

import '../../../../data/models/collaborator/quiz_game.model.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/quiz_path.controller.dart';
import 'components/owl_speech.component.dart';
import 'components/path_connector.painter.dart';
import 'components/path_layout.dart';
import 'components/path_node.component.dart';
import 'components/quiz_colors.dart';

String journeyEndLabel(QuizPathModel path) {
  if (path.courseCompleted) return 'Você concluiu o curso!';
  if (path.completionBonus > 0) {
    return 'Conclua todas as sessões e ganhe +${path.completionBonus} pontos de bônus';
  }
  return 'Conclua todas as sessões para chegar ao topo';
}

class QuizPathPage extends GetView<QuizPathController> {
  const QuizPathPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: controller.course.title,
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          final path = controller.path.value;
          if (controller.isLoading.value && path == null) {
            return const Center(child: ProgressAppComponent());
          }
          if (controller.error.value && path == null) {
            return ErrorScreen(tryAgainFunction: controller.load);
          }
          return RefreshIndicator(
            color: AppColor.pantone348C,
            onRefresh: controller.load,
            child: path == null || path.sections.isEmpty
                ? _empty()
                : SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(children: [_header(path), _path(path)]),
                  ),
          );
        }),
      ),
    );
  }

  Widget _empty() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: const [
        SizedBox(height: 40),
        OwlSpeechComponent(
          text:
              'Este curso ainda não tem sessões. Volte em breve para aprender e ganhar pontos comigo!',
          animation: 'medical_anim.json',
        ),
      ],
    );
  }

  Widget _header(QuizPathModel path) {
    final progress = path.totalSections == 0
        ? 0.0
        : path.completedSections / path.totalSections;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.fromLTRB(4, 12, 16, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [QuizColors.primary, QuizColors.primaryShadow],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          OwlComponent(
            size: 84,
            animation: 'medical_anim.json',
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                TextAppComponent(
                  value:
                      '${path.completedSections} de ${path.totalSections} sessões concluídas',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    color: QuizColors.gold,
                    backgroundColor: Colors.white24,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.stars_rounded,
                      color: QuizColors.gold,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    TextAppComponent(
                      value: '${path.totalPointsEarned} pontos ganhos no quiz',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Obx(
            () => IconButton(
              tooltip: controller.audio.enabled.value
                  ? 'Desligar sons'
                  : 'Ligar sons',
              onPressed: controller.audio.toggle,
              icon: Icon(
                controller.audio.enabled.value
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _path(QuizPathModel path) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final sections = path.sections;
        final centers = [
          for (var i = 0; i < sections.length; i++) PathLayout.center(i, width),
        ];
        final current = path.currentIndex;
        const endHeight = 260.0;

        return SizedBox(
          width: width,
          height: PathLayout.height(sections.length) + endHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                top: 20,
                child: SvgPicture.asset(
                  'assets/animations/nuvem_esquerda.svg',
                  width: 90,
                ),
              ),
              Positioned(
                right: 0,
                top: PathLayout.rowHeight * 2,
                child: SvgPicture.asset(
                  'assets/animations/nuvem_direita.svg',
                  width: 90,
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: PathConnectorPainter(
                    centers: [
                      ...centers,
                      Offset(
                        width / 2,
                        PathLayout.height(sections.length) + 60,
                      ),
                    ],
                    completed: [for (final s in sections) s.completed],
                  ),
                ),
              ),
              if (current != null) _owlBeside(current, centers[current], width),
              for (var i = 0; i < sections.length; i++)
                Positioned(
                  left: PathLayout.cardLeft(i, width),
                  top: PathLayout.top(i),
                  width: PathLayout.cardWidth,
                  child: PathNodeComponent(
                    section: sections[i],
                    index: i,
                    isCurrent: i == current,
                    onTap: () => controller.open(sections[i], i),
                  ),
                ),

              Positioned(
                left: 0,
                right: 0,
                top: PathLayout.height(sections.length) + 10,
                child: _journeyEnd(path),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _owlBeside(int index, Offset center, double width) {
    const size = 96.0;
    final left = PathLayout.cardLeft(index, width);
    final dx = PathLayout.starOnLeft(index)
        ? left - size - 4
        : left + PathLayout.cardWidth + 4;
    return Positioned(
      left: dx.clamp(0, width - size).toDouble(),
      top: center.dy - size / 2,
      child: OwlComponent(
        size: size,
        animation: 'medical_anim.json',
      ),
    );
  }

  Widget _journeyEnd(QuizPathModel path) {
    final done = path.courseCompleted || path.allCompleted;
    return Column(
      children: [
        SizedBox(
          width: 120,
          height: 100,
          child: done
              ? const RiveAnimation.asset(
                  'assets/animations/bau_coroa.riv',
                  fit: BoxFit.contain,
                )
              : SvgPicture.asset(
                  'assets/animations/bau_tesouro.svg',
                  fit: BoxFit.contain,
                ),
        ),

        const SizedBox(height: 8),
        TextAppComponent(
          value: journeyEndLabel(path),
          textAlign: TextAlign.center,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: QuizColors.primaryShadow,
        ),
        SizedBox(
          height: 200,
          child: RiveAnimation.asset('assets/animations/montanha.riv'),
        ),
      ],
    );
  }
}
