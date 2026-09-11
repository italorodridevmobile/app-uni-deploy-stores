import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../controller/update_profile.controller.dart';

class UpdateFinish extends StatefulWidget {
  Function onPressedNext;
  UpdateFinish({super.key,  required this.onPressedNext});

  @override
  State<UpdateFinish> createState() => _UpdateFinishState();
}

class _UpdateFinishState extends State<UpdateFinish> {
  final UpdateProfileController ctrl = Get.put(UpdateProfileController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgPicture.asset(
                'assets/svg/muito_bem.svg',
                width: 100,
                height: 100,
              ),
              const SizedBox(height: 20),
              ValueListenableBuilder(
                valueListenable: ctrl.ticketEvent,
                builder: (context, value, child) {
                  if (value != '') {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 22,
                            color: AppColor.pantone348C,
                          ),
                          children: [
                            const TextSpan(
                              text: "Ticket aberto com\n",
                              style: TextStyle(height: 0.96),
                            ),
                            const TextSpan(
                              text: "com sucesso\n\n",
                              style: TextStyle(
                                height: 0.96,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(
                              text: "Agora é só aguardar!\n\n",
                              style: TextStyle(
                                color: AppColor.neutral2,
                                height: 0.96,
                                fontSize: 16,
                              ),
                            ),
                            TextSpan(
                              text: "",
                              style: const TextStyle(height: 0.96),
                            ),
                          ],
                        ),
                      ),
                    );
                  } else {
                    return ProgressAppComponent();
                  }
                },
              ),
              const SizedBox(height: 50),
              SizedBox(
                width: 200,
                height: 42,
                child: ButtonAppComponent(
                  label: "Ir para o menu",
                  color: AppColor.pantone348C,
                  textColor: Colors.white,
                  padding: const EdgeInsets.all(0),
                  onPressed: () {
                    widget.onPressedNext();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
