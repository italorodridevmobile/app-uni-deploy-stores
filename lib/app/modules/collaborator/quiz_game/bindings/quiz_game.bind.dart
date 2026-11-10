import 'package:get/get.dart';

import '../controller/quiz_courses.controller.dart';
import '../controller/quiz_path.controller.dart';
import '../controller/quiz_play.controller.dart';
import '../services/quiz_audio.service.dart';

/// The audio service lives while the courses page is open (the path and play
/// pages are pushed on top of it), so all pages share the same players.
class QuizCoursesBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<QuizAudioService>(() => QuizAudioService(), fenix: true);
    Get.lazyPut<QuizCoursesController>(() => QuizCoursesController());
  }
}

class QuizPathBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<QuizAudioService>(() => QuizAudioService(), fenix: true);
    Get.lazyPut<QuizPathController>(() => QuizPathController());
  }
}

class QuizPlayBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<QuizAudioService>(() => QuizAudioService(), fenix: true);
    Get.lazyPut<QuizPlayController>(() => QuizPlayController());
  }
}
