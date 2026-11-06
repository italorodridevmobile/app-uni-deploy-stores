import 'package:get/get.dart';

import '../../../../data/models/collaborator/quiz_game.model.dart';
import '../../../../data/repository/collaborator/quiz_game.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../../routers/app_routers.dart';
import '../services/quiz_audio.service.dart';

/// Entry of the Game Quiz: the courses with the collaborator's progress. Owns
/// the menu music while the game pages are open.
class QuizCoursesController extends GetxController {
  final QuizGameRepository repo = QuizGameRepository();

  final Rxn<QuizCoursesModel> data = Rxn<QuizCoursesModel>();
  final RxBool isLoading = false.obs;
  final RxBool error = false.obs;

  final QuizAudioService audio = Get.find<QuizAudioService>();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onReady() {
    super.onReady();
    audio.playMusic();
  }

  @override
  void onClose() {
    audio.stopMusic();
    super.onClose();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = false;
    try {
      final Response res = await repo.getCourses(skipLoading: true);
      await AuthStatusCode.getStatus(
        res,
        (_) {
          if (res.body is Map) {
            data.value =
                QuizCoursesModel.fromJson(Map<String, dynamic>.from(res.body));
          }
        },
        (_) => error.value = true,
      );
    } catch (_) {
      error.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  /// Opens the learning path of the course and refreshes the progress on return.
  Future<void> open(QuizCourseModel course) async {
    await Get.toNamed(RoutesApp.QUIZ_GAME_PATH, arguments: course);
    await load();
  }
}
