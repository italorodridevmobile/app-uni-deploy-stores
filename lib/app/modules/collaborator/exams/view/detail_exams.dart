import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../data/models/collaborator/exam.model.dart';
import '../../../../services/config.service.dart';
import '../../../../services/profile.service.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/card_profile_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/exams.controller.dart';
import 'components/card_item_detail_exam.component.dart';

class DetailExams extends StatefulWidget {
  ExamsController ctrl;
  ExamModel data;

  DetailExams({super.key, required this.data, required this.ctrl});

  @override
  State<DetailExams> createState() => _DetailExamsState();
}

class _DetailExamsState extends State<DetailExams> {
  final ConfigService configService = Get.find<ConfigService>();
  final ProfileService profileService = Get.find<ProfileService>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            showMenu: false,
            onPressedMenu: () {},
            title: "Seus exames",
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ValueListenableBuilder(
            valueListenable: profileService.dataProfile,
            builder: (context, data, child) {
              if (data != null) {
                return Column(
                  children: [
                    CardProfileAppComponent(),
                    const SizedBox(height: 10),
                    CardItemDetailExamsComponent(data: widget.data),
                    const SizedBox(height: 10),
                    FutureBuilder<bool>(
                      future: widget.ctrl.eventExists(widget.data),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData || snapshot.data == false) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              children: [
                                SizedBox(height: 20),
                                TextAppComponent(
                                  textAlign: TextAlign.center,
                                  value:
                                      'Caso queira adicionar a data do seu exame na sua agenda, clique no botão abaixo.',
                                  fontSize: 16,
                                  color: AppColor.pantone7722C,
                                ),
                                SizedBox(height: 20),

                                Row(
                                  children: [
                                    Expanded(
                                      child: ButtonAppComponent(
                                        label: "Marcar na minha agenda",
                                        color: AppColor.pantone348C,
                                        textColor: Colors.white,
                                        padding: const EdgeInsets.all(0),
                                        onPressed: () async {
                                          widget.ctrl.addMyCalendar(
                                            widget.data,
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        } else {
                          return TextAppComponent(
                            value: 'Marcado na sua agenda ✓',
                            color: AppColor.statusBem,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          );
                        }
                      },
                    ),
                  ],
                );
              } else {
                return Padding(
                  padding: EdgeInsetsGeometry.symmetric(vertical: 100),
                  child: Center(
                    child: TextAppComponent(
                      value: 'Serviço indisponível \nno momento',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColor.pantone7722C,
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }

  getColorCard(status) {
    Color color = AppColor.neutral2;
    switch (status) {
      case 'Vencido':
        color = AppColor.danger;
        break;
      case 'Atenção':
        color = AppColor.warning;
        break;
      case 'Atualizado':
        color = AppColor.success;
        break;
      case 'Não se aplica':
        color = AppColor.neutral2;
        break;
    }
    return color;
  }
}
