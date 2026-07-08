enum StateQuestionnaireEnum {
  NOT_STARTED,
  STARTED,
  FINISHED;

  factory StateQuestionnaireEnum.fromApi(String string) {
    switch (string) {
      case "NOT_STARTED":
        return NOT_STARTED;
      case "STARTED":
        return STARTED;
      case "FINISHED":
        return FINISHED;
      default:
        throw "Not existent state";
    }
  }
}
