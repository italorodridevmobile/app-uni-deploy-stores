enum QuestionnaireImagesEnum {
  IMAGE_01,
  IMAGE_02,
  IMAGE_03,
  IMAGE_04,
  IMAGE_05;

  factory QuestionnaireImagesEnum.fromApi(String string) {
    switch (string) {
      case "DEFAULT_IMAGE_QUESTIONNAIRE_01":
        return IMAGE_01;
      case "DEFAULT_IMAGE_QUESTIONNAIRE_02":
        return IMAGE_02;
      case "DEFAULT_IMAGE_QUESTIONNAIRE_03":
        return IMAGE_03;
      case "DEFAULT_IMAGE_QUESTIONNAIRE_04":
        return IMAGE_04;
      case "DEFAULT_IMAGE_QUESTIONNAIRE_05":
        return IMAGE_05;
      default:
        return IMAGE_01;
    }
  }

  String toApi() {
    switch (this) {
      case IMAGE_01:
        return "DEFAULT_IMAGE_QUESTIONNAIRE_01";
      case IMAGE_02:
        return "DEFAULT_IMAGE_QUESTIONNAIRE_02";
      case IMAGE_03:
        return "DEFAULT_IMAGE_QUESTIONNAIRE_03";
      case IMAGE_04:
        return "DEFAULT_IMAGE_QUESTIONNAIRE_04";
      case IMAGE_05:
        return "DEFAULT_IMAGE_QUESTIONNAIRE_05";
    }
  }

  String toURL() {
    switch (this) {
      case IMAGE_01:
        return "assets/images/anxiety-intro-questionnaire.png";
      case IMAGE_02:
        return "assets/images/weel-being-intro-questionnaire.png";
      case IMAGE_03:
        return "assets/images/depression-intro-questionnaire.png";
      case IMAGE_04:
        return "assets/images/burnout-intro-questionnaire.png";
      case IMAGE_05:
        return "assets/images/satisfaction-intro-questionnaire.png";
    }
  }
}
