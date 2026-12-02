import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';

class QuizGameRepository {
  ApiProvider api = ApiProvider();

  Future<Response> getCourses({bool skipLoading = false}) async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/quiz-game/courses', skipLoading: skipLoading),
    );
  }

  Future<Response> getPath(int courseId, {bool skipLoading = false}) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
          router: '/quiz-game/courses/$courseId/sections',
          skipLoading: skipLoading),
    );
  }

  Future<Response> startAttempt(int sectionId) async {
    return await AsyncExtension.retry(
      () => api.sendPost(router: '/quiz-game/sections/$sectionId/attempts'),
    );
  }

  Future<Response> answer({
    required int attemptId,
    required int questionId,
    required int optionId,
  }) async {
    return await api.sendPost(
      router: '/quiz-game/attempts/$attemptId/answers',
      body: {'questionId': questionId, 'optionId': optionId},
      skipLoading: true,
    );
  }

  Future<Response> finish(int attemptId) async {
    return await AsyncExtension.retry(
      () => api.sendPost(router: '/quiz-game/attempts/$attemptId/finish'),
    );
  }
}
