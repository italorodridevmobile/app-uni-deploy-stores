import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';

/// Game Quiz endpoints (`/quiz-game`). The player is resolved from the token.
class QuizGameRepository {
  ApiProvider api = ApiProvider();

  Future<Response> getCourses({bool skipLoading = false}) async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/quiz-game/courses', skipLoading: skipLoading),
    );
  }

  /// Learning path of the course: its sections with the state of each one.
  Future<Response> getPath(int courseId, {bool skipLoading = false}) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
          router: '/quiz-game/courses/$courseId/sections',
          skipLoading: skipLoading),
    );
  }

  /// Starts the section or resumes the attempt in progress.
  Future<Response> startAttempt(int sectionId) async {
    return await AsyncExtension.retry(
      () => api.sendPost(router: '/quiz-game/sections/$sectionId/attempts'),
    );
  }

  /// Not retried: a replayed answer would come back as "already answered".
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

  /// Safe to retry: finishing an already finished attempt returns the same result.
  Future<Response> finish(int attemptId) async {
    return await AsyncExtension.retry(
      () => api.sendPost(router: '/quiz-game/attempts/$attemptId/finish'),
    );
  }
}
