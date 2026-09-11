import 'dart:io';
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';
import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../routers/app_routers.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/update_profile.controller.dart';
import 'components/progress.component.dart';

class UpdateAddress extends StatefulWidget {
  bool? enableBackButton;
  bool? showProgress;
  bool isUpdateAllProfile;

  UpdateAddress({
    super.key,
    required this.enableBackButton,
    required this.showProgress,
    required this.isUpdateAllProfile,
  });

  @override
  State<UpdateAddress> createState() => _UpdateAddressState();
}

class _UpdateAddressState extends State<UpdateAddress> {
  final ConfigService configService = Get.put(ConfigService());
  final UpdateProfileController ctrl = Get.put(UpdateProfileController());
  final GlobalKey key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = configService.isLoading;
      return LoadingOverlay(
        isLoading: isLoading,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          appBar: AppBar(
            bottom: PreferredSize(
              preferredSize: Size(double.infinity, 0),
              child: ToolbarAppComponent(
                onPressedMenu: () {},
                title: "Endereço",
                showMenu: false,
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsetsGeometry.all(16),
                child: Column(
                  children: [
                    widget.showProgress == true
                        ? ProgressBarUpdateProfile(
                            actualProgress: 0,
                            totalProgress: 2,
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
                              text: "Informe seu novo",
                              style: TextStyle(height: 0.96),
                            ),
                            TextSpan(
                              text: " endereço.",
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
                    SizedBox(
                      height: 750,
                      child: ValueListenableBuilder(
                        valueListenable: ctrl.apiCepData,
                        builder: (context, data, child) {
                          if (data != null) {
                            return form(
                              enableRoad: true,
                              enableNeighborhood: true,
                              enableNumber: true,
                              enableComplement: true,
                            );
                          } else {
                            return form(
                              enableRoad: false,
                              enableNeighborhood: false,
                              enableNumber: false,
                              enableComplement: false,
                            );
                          }
                        },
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
                                        ctrl.validFormAddress(context: context);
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
      );
    });
  }

  Widget form({
    required bool enableRoad,
    required bool enableNeighborhood,
    required bool enableNumber,
    required bool enableComplement,
  }) {
    return Form(
      key: key,
      child: Column(
        children: [
          SizedBox(height: 30),
          InputTextAppComponent(
            textEditingController: ctrl.editTextCepCtrl,
            onChanged: (value) {
              ctrl.searchCep(context);
            },
            onSubmitted: (value) {
              ctrl.searchCep(context);
            },
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              CepInputFormatter(),
            ],
            labelText: 'CEP',
            textInputType: TextInputType.number,
            hintText: 'Informe o CEP',
            textInputAction: TextInputAction.next,
            maxLines: 8,
          ),
          SizedBox(height: 8),
          InputTextAppComponent(
            textEditingController: ctrl.editTextRoadCtrl,
            labelText: 'Rua',
            hintText: 'Informe o nome da rua',
            textInputAction: TextInputAction.next,
            maxLength: 500,
            enabled: enableRoad,
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 90,
                child: InputTextAppComponent(
                  textEditingController: ctrl.editTextNumberCtrl,
                  labelText: 'Número',
                  textInputType: TextInputType.number,
                  hintText: '000',
                  textInputAction: TextInputAction.next,
                  maxLength: 10,
                  enabled: enableNumber,
                ),
              ),
              SizedBox(height: 8),
              SizedBox(
                width: 240,
                child: InputTextAppComponent(
                  textEditingController: ctrl.editTextDistrictCtrl,
                  labelText: 'Bairro',
                  hintText: 'Informe o nome do bairro',
                  textInputAction: TextInputAction.next,
                  maxLength: 100,
                  enabled: enableNeighborhood,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          InputTextAppComponent(
            textEditingController: ctrl.editTextComplementCtrl,
            labelText: 'Complemento',
            hintText: 'Complemento',
            textInputAction: TextInputAction.next,
            maxLength: 100,
            enabled: enableNumber,
          ),

          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 180,
                child: InputTextAppComponent(
                  textEditingController: ctrl.editTextCityCtrl,
                  labelText: 'Cidade',
                  hintText: 'Cidade',
                  textInputAction: TextInputAction.next,
                  maxLength: 100,
                  enabled: false,
                ),
              ),
              SizedBox(height: 8),
              SizedBox(
                width: 150,
                child: InputTextAppComponent(
                  textEditingController: ctrl.editTextStateCtrl,
                  labelText: 'Estado',
                  hintText: 'Estado',
                  textInputAction: TextInputAction.next,
                  maxLength: 100,
                  enabled: false,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            'Anexe um comprovante de residência',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontFamily: AppFont.UnimedSans,
              color: AppColor.pantone7722C,
            ),
          ),
          const SizedBox(height: 6),
          ValueListenableBuilder(
            valueListenable: ctrl.previewDocFile,
            builder: (context, File? file, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 250,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(16),
                      image: ctrl.previewDocFile.value != null
                          ? DecorationImage(
                              image: FileImage(ctrl.previewDocFile.value!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: ctrl.previewDocFile.value == null
                        ? Center(
                            child: Icon(
                              Icons.image,
                              size: 60,
                              color: Colors.grey,
                            ),
                          )
                        : null,
                  ),

                  Container(
                    height: 250,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: AppColor.neutral2.withAlpha(60),
                      border: Border.all(color: AppColor.neutral2, width: 1),
                    ),
                  ),

                  Obx(() {
                    final isLoading = ctrl.isLoading.value;
                    return isLoading == false
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Platform.isAndroid
                                  ? SizedBox(
                                      width: 200,
                                      child: ButtonAppComponent(
                                        onPressed: () {
                                          Get.toNamed(
                                            RoutesApp.ESCANER_DOCUMENTOS,
                                          );
                                        },
                                        padding: EdgeInsetsGeometry.all(10),
                                        borderRadius: 100,
                                        label: 'Escanear documento',
                                        color: AppColor.pantone7722C,
                                      ),
                                    )
                                  : Container(),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: 200,
                                child: ButtonAppComponent(
                                  onPressed: ctrl.getDocFromGallery,
                                  padding: EdgeInsetsGeometry.all(10),
                                  borderRadius: 100,
                                  label: 'Selecionar da galeria',
                                  color: AppColor.pantone7722C,
                                ),
                              ),
                            ],
                          )
                        : ProgressAppComponent();
                  }),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
