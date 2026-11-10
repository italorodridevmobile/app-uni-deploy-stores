import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/checkbox_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/share_idea.controller.dart';

class ShareYourIdeaPage extends GetView<ShareIdeaController> {
  final ConfigService configService = Get.find<ConfigService>();

  ShareYourIdeaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: Size(double.infinity, 0),
          child: ToolbarAppComponent(
            onPressedMenu: () {},
            title: "Compartilhe sua ideia",
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Column(
              children: [
                SizedBox(height: 30),
                TextAppComponent(
                  value: 'Compartilhe sua \nideia com a gente',
                  color: AppColor.pantone348C,
                  fontSize: 24,
                  fontFamily: AppFont.UnimedSlab,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                TextAppComponent(
                  fontWeight: FontWeight.w400,
                  fontSize: 16,
                  textAlign: TextAlign.center,
                  fontFamily: AppFont.UnimedSans,
                  color: AppColor.pantone7722C,
                  value:
                      'Tem uma ideia inovadora de projeto \nou ação? Envie aqui! Toda sugestão \né bem-vinda e pode gerar contribuições \nvaliosas.',
                ),
                SizedBox(height: 8),
                ValueListenableBuilder(
                  valueListenable: controller.stepsLoading,
                  builder: (context, isLoadingStep, child) {
                    return Padding(
                      padding: EdgeInsetsGeometry.all(30),
                      child: buildLoading(isLoadingStep),
                    );
                  },
                ),
                ValueListenableBuilder(
                  valueListenable: controller.stepsLoading,
                  builder: (context, isLoadingStep, child) {
                    return isLoadingStep != 0
                        ? Container()
                        : Column(
                            children: [
                              Padding(
                                padding: EdgeInsetsGeometry.only(
                                  left: 30,
                                  right: 30,
                                  top: 10,
                                ),
                                child: Center(
                                  child: Row(
                                    children: [
                                      CheckboxAppComponent(
                                        initialValue: false,
                                        iconColor: Colors.white,
                                        checkedBorderColor:
                                            AppColor.pantone382C,
                                        checkedFillColor: AppColor.pantone382C,
                                        onChanged: (isCheck) {
                                          FocusScope.of(context).unfocus();
                                          controller.isCheckAnonymous.value =
                                              isCheck;
                                        },
                                      ),
                                      SizedBox(width: 8),
                                      TextAppComponent(
                                        value: 'Quero enviar de forma anônima',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsetsGeometry.only(
                                  left: 30,
                                  right: 30,
                                  top: 30,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: ButtonAppComponent(
                                        label: 'Enviar sugestão',
                                        padding: EdgeInsetsGeometry.symmetric(
                                          horizontal: 10,
                                        ),
                                        borderRadius: 12,
                                        onPressed: () {
                                          FocusScope.of(context).unfocus();
                                          controller.showAlertConfirmation(
                                            context,
                                            onCancel: () {
                                              FocusScope.of(context).unfocus();
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildLoading(int isLoading) {
    int maxLength = 1000;
    late Widget widgetBody;
    switch (isLoading) {
      case 0:
        widgetBody = ValueListenableBuilder(
          valueListenable: controller.counterTextEvent,
          builder: (context, int value, child) {
            return InputTextAppComponent(
              textEditingController: controller.editTextOpinionCtrl,
              onChanged: (value) {
                controller.counterTextEvent.value = (maxLength - value.length);
              },
              enabled: configService.isLoading == false,
              hintText: 'Descreva sua ideia aqui...',
              borderColor: AppColor.light,
              fillColor: AppColor.neutral3,
              textInputAction: TextInputAction.next,
              minLines: 10,
              maxLines: 10,
              counterText: '${controller.counterTextEvent.value}/$maxLength',
              maxLength: maxLength,
            );
          },
        );
        break;
      case 1:
        widgetBody = Column(
          children: [
            TextComponent(
              value: 'Aguarde um momento, criptografando mensagem.',
            ),
            LinearProgressIndicator(
              color: AppColor.pantone382C,
              backgroundColor: AppColor.neutral3,
            ),
          ],
        );
        break;
      case 3:
        widgetBody = Column(
          children: [
            TextComponent(value: 'Análisando mensagem...'),
            LinearProgressIndicator(
              color: AppColor.pantone382C,
              backgroundColor: AppColor.neutral3,
            ),
          ],
        );
    }
    return widgetBody;
  }
}
