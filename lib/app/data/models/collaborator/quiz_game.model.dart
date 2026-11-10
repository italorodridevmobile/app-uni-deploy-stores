// Game Quiz: courses, the learning path of sections of a course, attempts,
// answers and results.
// Mirrors the backend `/quiz-game` responses.

int _int(dynamic value, [int fallback = 0]) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? fallback;

int? _intOrNull(dynamic value) =>
    value == null ? null : (value is num ? value.toInt() : int.tryParse('$value'));

DateTime? _date(dynamic value) =>
    value == null ? null : DateTime.tryParse('$value');

String? _text(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

List<T> _list<T>(dynamic value, T Function(Map<String, dynamic>) fromJson) {
  if (value is! List) return [];
  return value
      .whereType<Map>()
      .map((e) => fromJson(Map<String, dynamic>.from(e)))
      .toList();
}

/// State of a section on the collaborator's path (backend QuizSectionState).
enum QuizSectionState {
  locked,
  available,
  inProgress,
  cooldown,
  completed;

  static QuizSectionState fromApi(String? value) {
    switch (value) {
      case 'AVAILABLE':
        return QuizSectionState.available;
      case 'IN_PROGRESS':
        return QuizSectionState.inProgress;
      case 'COOLDOWN':
        return QuizSectionState.cooldown;
      case 'COMPLETED':
        return QuizSectionState.completed;
      default:
        return QuizSectionState.locked;
    }
  }

  /// Can be opened to play (start, resume or play again).
  bool get playable =>
      this == QuizSectionState.available ||
      this == QuizSectionState.inProgress ||
      this == QuizSectionState.completed;
}

/// Courses available to the collaborator (`GET /quiz-game/courses`).
class QuizCoursesModel {
  final int totalPointsEarned;
  final List<QuizCourseModel> courses;

  QuizCoursesModel({required this.totalPointsEarned, required this.courses});

  factory QuizCoursesModel.fromJson(Map<String, dynamic> json) =>
      QuizCoursesModel(
        totalPointsEarned: _int(json['totalPointsEarned']),
        courses: _list(json['courses'], QuizCourseModel.fromJson),
      );
}

class QuizCourseModel {
  final int id;
  final String title;
  final String? description;
  final int position;
  final int totalSections;
  final int completedSections;
  final int completionBonus;

  /// Every section was finished at least once.
  final bool completed;

  /// The completion bonus was already credited (once per course).
  final bool bonusReceived;

  /// Some section has saved progress to resume.
  final bool inProgress;

  QuizCourseModel({
    required this.id,
    required this.title,
    this.description,
    this.position = 0,
    this.totalSections = 0,
    this.completedSections = 0,
    this.completionBonus = 0,
    this.completed = false,
    this.bonusReceived = false,
    this.inProgress = false,
  });

  factory QuizCourseModel.fromJson(Map<String, dynamic> json) =>
      QuizCourseModel(
        id: _int(json['id']),
        title: json['title']?.toString() ?? '',
        description: _text(json['description']),
        position: _int(json['position']),
        totalSections: _int(json['totalSections']),
        completedSections: _int(json['completedSections']),
        completionBonus: _int(json['completionBonus']),
        completed: json['completed'] == true,
        bonusReceived: json['bonusReceived'] == true,
        inProgress: json['inProgress'] == true,
      );

  double get progress =>
      totalSections == 0 ? 0 : (completedSections / totalSections).clamp(0, 1).toDouble();

  /// The bonus can still be earned by finishing the course.
  bool get bonusPending => completionBonus > 0 && !bonusReceived;
}

/// Learning path of one course (`GET /quiz-game/courses/{id}/sections`).
class QuizPathModel {
  final int courseId;
  final String courseTitle;
  final String? courseDescription;
  final int completionBonus;
  final bool courseCompleted;
  final int totalSections;
  final int completedSections;
  final int totalPointsEarned;
  final List<QuizPathSectionModel> sections;

  QuizPathModel({
    this.courseId = 0,
    this.courseTitle = '',
    this.courseDescription,
    this.completionBonus = 0,
    this.courseCompleted = false,
    required this.totalSections,
    required this.completedSections,
    required this.totalPointsEarned,
    required this.sections,
  });

  factory QuizPathModel.fromJson(Map<String, dynamic> json) => QuizPathModel(
        courseId: _int(json['courseId']),
        courseTitle: json['courseTitle']?.toString() ?? '',
        courseDescription: _text(json['courseDescription']),
        completionBonus: _int(json['completionBonus']),
        courseCompleted: json['courseCompleted'] == true,
        totalSections: _int(json['totalSections']),
        completedSections: _int(json['completedSections']),
        totalPointsEarned: _int(json['totalPointsEarned']),
        sections: _list(json['sections'], QuizPathSectionModel.fromJson),
      );

  bool get allCompleted =>
      sections.isNotEmpty && sections.every((s) => s.completed);

  /// Index of the section the owl points to: in progress first, then the first
  /// one never finished, then the first one that can be replayed.
  int? get currentIndex {
    final inProgress =
        sections.indexWhere((s) => s.state == QuizSectionState.inProgress);
    if (inProgress >= 0) return inProgress;
    final available =
        sections.indexWhere((s) => s.state == QuizSectionState.available);
    if (available >= 0) return available;
    final replay =
        sections.indexWhere((s) => s.state == QuizSectionState.completed);
    return replay >= 0 ? replay : null;
  }
}

class QuizPathSectionModel {
  final int id;
  final String title;
  final String? description;
  final int position;
  final int totalQuestions;
  final int pointsPerCorrect;
  final int perfectBonus;
  final int maxPoints;
  final int cooldownDays;
  final QuizSectionState state;
  final bool completed;
  final int answeredCount;
  final int? lastCorrectCount;
  final int? lastTotalQuestions;
  final int? lastPointsAwarded;
  final DateTime? lastFinishedAt;
  final DateTime? availableAt;
  final int? daysRemaining;

  QuizPathSectionModel({
    required this.id,
    required this.title,
    this.description,
    this.position = 0,
    this.totalQuestions = 0,
    this.pointsPerCorrect = 0,
    this.perfectBonus = 0,
    this.maxPoints = 0,
    this.cooldownDays = 0,
    this.state = QuizSectionState.locked,
    this.completed = false,
    this.answeredCount = 0,
    this.lastCorrectCount,
    this.lastTotalQuestions,
    this.lastPointsAwarded,
    this.lastFinishedAt,
    this.availableAt,
    this.daysRemaining,
  });

  factory QuizPathSectionModel.fromJson(Map<String, dynamic> json) =>
      QuizPathSectionModel(
        id: _int(json['id']),
        title: json['title']?.toString() ?? '',
        description: _text(json['description']),
        position: _int(json['position']),
        totalQuestions: _int(json['totalQuestions']),
        pointsPerCorrect: _int(json['pointsPerCorrect']),
        perfectBonus: _int(json['perfectBonus']),
        maxPoints: _int(json['maxPoints']),
        cooldownDays: _int(json['cooldownDays']),
        state: QuizSectionState.fromApi(json['state']?.toString()),
        completed: json['completed'] == true,
        answeredCount: _int(json['answeredCount']),
        lastCorrectCount: _intOrNull(json['lastCorrectCount']),
        lastTotalQuestions: _intOrNull(json['lastTotalQuestions']),
        lastPointsAwarded: _intOrNull(json['lastPointsAwarded']),
        lastFinishedAt: _date(json['lastFinishedAt']),
        availableAt: _date(json['availableAt']),
        daysRemaining: _intOrNull(json['daysRemaining']),
      );

  /// 0..1 progress of the attempt in progress.
  double get progress =>
      totalQuestions == 0 ? 0 : (answeredCount / totalQuestions).clamp(0, 1);
}

class QuizOptionModel {
  final int id;
  final String text;

  QuizOptionModel({required this.id, required this.text});

  factory QuizOptionModel.fromJson(Map<String, dynamic> json) =>
      QuizOptionModel(id: _int(json['id']), text: json['text']?.toString() ?? '');
}

class QuizAnswerResultModel {
  final int questionId;
  final int? selectedOptionId;
  final bool correct;
  final int? correctOptionId;
  final String? correctOptionText;
  final String? explanation;
  final int answeredCount;
  final int totalQuestions;
  final bool allAnswered;

  QuizAnswerResultModel({
    required this.questionId,
    this.selectedOptionId,
    required this.correct,
    this.correctOptionId,
    this.correctOptionText,
    this.explanation,
    this.answeredCount = 0,
    this.totalQuestions = 0,
    this.allAnswered = false,
  });

  factory QuizAnswerResultModel.fromJson(Map<String, dynamic> json) =>
      QuizAnswerResultModel(
        questionId: _int(json['questionId']),
        selectedOptionId: _intOrNull(json['selectedOptionId']),
        correct: json['correct'] == true,
        correctOptionId: _intOrNull(json['correctOptionId']),
        correctOptionText: _text(json['correctOptionText']),
        explanation: _text(json['explanation']),
        answeredCount: _int(json['answeredCount']),
        totalQuestions: _int(json['totalQuestions']),
        allAnswered: json['allAnswered'] == true,
      );
}

class QuizQuestionModel {
  final int id;
  final String statement;
  final int position;
  final List<QuizOptionModel> options;

  /// Saved answer when the attempt is resumed.
  final QuizAnswerResultModel? answer;

  QuizQuestionModel({
    required this.id,
    required this.statement,
    this.position = 0,
    this.options = const [],
    this.answer,
  });

  factory QuizQuestionModel.fromJson(Map<String, dynamic> json) =>
      QuizQuestionModel(
        id: _int(json['id']),
        statement: json['statement']?.toString() ?? '',
        position: _int(json['position']),
        options: _list(json['options'], QuizOptionModel.fromJson),
        answer: json['answer'] is Map
            ? QuizAnswerResultModel.fromJson(
                Map<String, dynamic>.from(json['answer']))
            : null,
      );
}

class QuizAttemptModel {
  final int attemptId;
  final int sectionId;
  final String title;
  final String? description;
  final int pointsPerCorrect;
  final int perfectBonus;
  final int maxPoints;
  final int totalQuestions;
  final int answeredCount;
  final int correctCount;
  final bool resumed;
  final DateTime? startedAt;
  final List<QuizQuestionModel> questions;

  QuizAttemptModel({
    required this.attemptId,
    required this.sectionId,
    required this.title,
    this.description,
    this.pointsPerCorrect = 0,
    this.perfectBonus = 0,
    this.maxPoints = 0,
    this.totalQuestions = 0,
    this.answeredCount = 0,
    this.correctCount = 0,
    this.resumed = false,
    this.startedAt,
    this.questions = const [],
  });

  factory QuizAttemptModel.fromJson(Map<String, dynamic> json) =>
      QuizAttemptModel(
        attemptId: _int(json['attemptId']),
        sectionId: _int(json['sectionId']),
        title: json['title']?.toString() ?? '',
        description: _text(json['description']),
        pointsPerCorrect: _int(json['pointsPerCorrect']),
        perfectBonus: _int(json['perfectBonus']),
        maxPoints: _int(json['maxPoints']),
        totalQuestions: _int(json['totalQuestions']),
        answeredCount: _int(json['answeredCount']),
        correctCount: _int(json['correctCount']),
        resumed: json['resumed'] == true,
        startedAt: _date(json['startedAt']),
        questions: _list(json['questions'], QuizQuestionModel.fromJson),
      );

  /// Where to resume: the first question without a saved answer
  /// ([questions.length] when everything was answered).
  int get firstUnansweredIndex {
    final index = questions.indexWhere((q) => q.answer == null);
    return index < 0 ? questions.length : index;
  }
}

class QuizFinishResultModel {
  final int attemptId;
  final int sectionId;
  final String title;
  final int correctCount;
  final int totalQuestions;
  final bool perfect;
  final int pointsAwarded;
  final int maxPoints;
  final int durationSeconds;
  final DateTime? finishedAt;
  final DateTime? nextAvailableAt;
  final int? courseId;
  final String? courseTitle;

  /// This attempt completed the course for the first time.
  final bool courseCompleted;
  final int courseBonusAwarded;

  QuizFinishResultModel({
    required this.attemptId,
    required this.sectionId,
    required this.title,
    required this.correctCount,
    required this.totalQuestions,
    required this.perfect,
    required this.pointsAwarded,
    this.maxPoints = 0,
    this.durationSeconds = 0,
    this.finishedAt,
    this.nextAvailableAt,
    this.courseId,
    this.courseTitle,
    this.courseCompleted = false,
    this.courseBonusAwarded = 0,
  });

  factory QuizFinishResultModel.fromJson(Map<String, dynamic> json) =>
      QuizFinishResultModel(
        attemptId: _int(json['attemptId']),
        sectionId: _int(json['sectionId']),
        title: json['title']?.toString() ?? '',
        correctCount: _int(json['correctCount']),
        totalQuestions: _int(json['totalQuestions']),
        perfect: json['perfect'] == true,
        pointsAwarded: _int(json['pointsAwarded']),
        maxPoints: _int(json['maxPoints']),
        durationSeconds: _int(json['durationSeconds']),
        finishedAt: _date(json['finishedAt']),
        nextAvailableAt: _date(json['nextAvailableAt']),
        courseId: _intOrNull(json['courseId']),
        courseTitle: _text(json['courseTitle']),
        courseCompleted: json['courseCompleted'] == true,
        courseBonusAwarded: _int(json['courseBonusAwarded']),
      );

  int get scorePercent =>
      totalQuestions == 0 ? 0 : (correctCount * 100 / totalQuestions).round();

  /// mm:ss (or h:mm:ss for long attempts).
  String get durationLabel {
    final d = Duration(seconds: durationSeconds);
    String two(int n) => n.toString().padLeft(2, '0');
    final minutes = two(d.inMinutes.remainder(60));
    final seconds = two(d.inSeconds.remainder(60));
    return d.inHours > 0 ? '${d.inHours}:$minutes:$seconds' : '$minutes:$seconds';
  }
}
