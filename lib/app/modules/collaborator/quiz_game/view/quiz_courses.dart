import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/models/collaborator/quiz_game.model.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/quiz_courses.controller.dart';
import 'components/owl_speech.component.dart';
import 'components/quiz_colors.dart';

/// Colors of the course cards, picked by position so the same course keeps its color.
const List<(Color, Color)> courseCardColors = [
  (QuizColors.primary, QuizColors.primaryShadow),
  (Color(0xFF1CB0F6), Color(0xFF1899D6)),
  (Color(0xFFFF9600), Color(0xFFE07F00)),
  (Color(0xFFCE82FF), Color(0xFFA568CC)),
  (Color(0xFFFF4B4B), Color(0xFFD33131)),
];

(Color, Color) courseCardColor(int index) =>
    courseCardColors[index % courseCardColors.length];

String courseStatusLabel(QuizCourseModel course) {
  if (course.completed) return 'Curso concluído';
  if (course.inProgress) return 'Em andamento';
  if (course.completedSections == 0) return 'Novo';
  return '${course.completedSections} de ${course.totalSections} sessões';
}

class QuizCoursesPage extends GetView<QuizCoursesController> {
  const QuizCoursesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Quizzes',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          final data = controller.data.value;
          if (controller.isLoading.value && data == null) {
            return const Center(child: ProgressAppComponent());
          }
          if (controller.error.value && data == null) {
            return ErrorScreen(tryAgainFunction: controller.load);
          }
          final courses = data?.courses ?? const <QuizCourseModel>[];
          return RefreshIndicator(
            color: AppColor.pantone348C,
            onRefresh: controller.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                _header(data?.totalPointsEarned ?? 0),
                const SizedBox(height: 20),
                if (courses.isEmpty)
                  const OwlSpeechComponent(
                    animation: 'medical_anim.json',
                    text:
                        'Ainda não há cursos por aqui. Volte em breve para aprender e ganhar pontos comigo!',
                  )
                else ...[
                  TextAppComponent(
                    value: 'Escolha um curso',
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: QuizColors.text,
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < courses.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _CourseCard(
                        course: courses[i],
                        colors: courseCardColor(i),
                        onTap: () => controller.open(courses[i]),
                      ),
                    ),
                ],
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _header(int points) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 10, 8, 10),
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
          OwlComponent(size: 84, animation: 'points_anim.json'),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextAppComponent(
                  value: 'Aprenda e ganhe pontos',
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.stars_rounded,
                      color: QuizColors.gold,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: TextAppComponent(
                        value: '$points pontos ganhos nos quizzes',
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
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
}

/// 3D card (darker bottom edge, like the game buttons) with the course progress.
class _CourseCard extends StatelessWidget {
  final QuizCourseModel course;
  final (Color, Color) colors;
  final VoidCallback onTap;

  const _CourseCard({
    required this.course,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (color, shadow) = colors;
    final sections =
        '${course.completedSections} de ${course.totalSections} '
        '${course.totalSections == 1 ? 'sessão concluída' : 'sessões concluídas'}';
    return Semantics(
      button: true,
      label: '${course.title}. ${courseStatusLabel(course)}. $sections',
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: shadow, offset: const Offset(0, 5)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          course.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _chip(
                        courseStatusLabel(course),
                        course.completed
                            ? Icons.emoji_events_rounded
                            : Icons.play_arrow_rounded,
                      ),
                    ],
                  ),
                  if (course.description != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      course.description!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: course.progress,
                      minHeight: 10,
                      color: QuizColors.gold,
                      backgroundColor: Colors.white30,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          sections,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (course.bonusPending)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.stars_rounded,
                              color: QuizColors.gold,
                              size: 18,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '+${course.completionBonus} ao concluir',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 2),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
