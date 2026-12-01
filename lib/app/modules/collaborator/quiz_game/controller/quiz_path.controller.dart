import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../data/models/collaborator/quiz_game.model.dart';
import '../../../../data/repository/collaborator/quiz_game.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../services/quiz_audio.service.dart';

class QuizPathController extends GetxController {
  final QuizGameRepository repo = QuizGameRepository();

  late final QuizCourseModel course;

  final Rxn<QuizPathModel> path = Rxn<QuizPathModel>();
  final RxBool isLoading = false.obs;
  final RxBool error = false.obs;

  final QuizAudioService audio = Get.find<QuizAudioService>();

  @override
  void onInit() {
    super.onInit();
    course = Get.arguments as QuizCourseModel;
    load();
  }

  String get title => path.value?.courseTitle.isNotEmpty == true
      ? path.value!.courseTitle
      : course.title;

  Future<void> load() async {
    isLoading.value = true;
    error.value = false;
    try {
      final Response res = await repo.getPath(course.id, skipLoading: true);
      await AuthStatusCode.getStatus(res, (_) {
        if (res.body is Map) {
          path.value = QuizPathModel.fromJson(
            Map<String, dynamic>.from(res.body),
          );
        }
      }, (_) => error.value = true);
    } catch (_) {
      error.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> open(QuizPathSectionModel section, int index) async {
    switch (section.state) {
      case QuizSectionState.locked:
        final previous = index > 0
            ? path.value?.sections[index - 1].title
            : null;
        _snack(
          previous == null
              ? 'Esta sessão ainda está bloqueada.'
              : 'Conclua "$previous" para desbloquear esta sessão.',
        );
        return;
      case QuizSectionState.cooldown:
        final availableAt = section.availableAt;
        final days = section.daysRemaining ?? 1;
        _snack(
          'Você já concluiu esta sessão neste quadrimestre. Ela volta a '
          'ficar disponível ${availableAt != null ? 'em ${DateFormat('dd/MM/yyyy').format(availableAt)}' : 'em $days dia${days == 1 ? '' : 's'}'}.',
        );
        return;
      default:
        break;
    }
    await audio.stopMusic();
    await Get.toNamed(RoutesApp.QUIZ_GAME_PLAY, arguments: section);
    await load();
    await audio.playMusic();
  }

  void _snack(String text) {
    SnackbarAppComponent.show(Get.context!, text: text);
  }
}
