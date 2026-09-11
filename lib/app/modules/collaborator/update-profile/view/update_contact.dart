import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/update_profile.controller.dart';
import 'components/progress.component.dart';

class UpdateContact extends StatefulWidget {
  bool enableBackButton;
  bool showProgress;
  bool isUpdateAllProfile;

  UpdateContact({
    super.key,
    required this.enableBackButton,
    required this.showProgress,
    required this.isUpdateAllProfile,
  });

  @override
  State<UpdateContact> createState() => _UpdateContactState();
}

class _UpdateContactState extends State<UpdateContact> {
  final ConfigService configService = Get.put(ConfigService());
  final UpdateProfileController ctrl = Get.put(UpdateProfileController());
  final GlobalKey key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = configService.isLoading;
      return LoadingOverlay(
        isLoading: isLoading,
        color: Colors.white,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          appBar: AppBar(
            bottom: PreferredSize(
              preferredSize: Size(double.infinity, 0),
              child: ToolbarAppComponent(
                onPressedMenu: () {},
                title: "Contato",
                showMenu: false,
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsetsGeometry.all(16),
                child: Form(
                  key: key,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 500,
                        child: Column(
                          children: [
                            widget.showProgress == true
                                ? ProgressBarUpdateProfile(
                                    actualProgress: 1,
                                    totalProgress: 3,
                                    color: AppColor.success,
                                  )
                                : Container(),
                            Padding(
                              padding: EdgeInsetsGeometry.only(
                                left: 10,
                                right: 10,
                                top: 10,
                              ),
                              child: RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: 22,
                                    color: AppColor.pantone348C,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: "Informe seu novo telefone de ",
                                      style: TextStyle(height: 0.96),
                                    ),
                                    TextSpan(
                                      text: "contato.",
                                      style: TextStyle(
                                        height: 0.96,
                                        fontWeight: FontWeight.w600,
                                        color: AppColor.pantone348C,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 30),
                            SizedBox(height: 8),
                            InputTextAppComponent(
                              textEditingController: ctrl.editTextPhoneCtrl,
                              labelText: 'Telefone',
                              textInputType: TextInputType.phone,
                              maxLength: 15,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                TelefoneInputFormatter(),
                              ],
                              hintText: 'Informe seu telefone',
                              textInputAction: TextInputAction.next,
                            ),
                            SizedBox(height: 8),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsGeometry.symmetric(vertical: 50),
                        child: Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 42,
                                child: isLoading == false
                                    ? ButtonAppComponent(
                                        label: "Solicitar atualização",
                                        color: AppColor.pantone348C,
                                        textColor: Colors.white,
                                        padding: const EdgeInsets.all(0),
                                        onPressed: () {
                                          ctrl.validFormContact(
                                            context: context,
                                          );
                                        },
                                      )
                                    : Container(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
