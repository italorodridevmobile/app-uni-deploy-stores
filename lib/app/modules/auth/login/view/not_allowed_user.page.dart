import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../services/authentication.service.dart';
import '../../../utils/components/button_app.component.dart';

class NotAllowedUserPage extends StatelessWidget {
  NotAllowedUserPage({super.key});

  final AuthenticationService _authenticationService = Get.find<AuthenticationService>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/logo_app.png', 
                      width: 100,
                      height: 100,
                      fit: BoxFit.contain
                    ,),
                    const SizedBox(height: 25,),
                    Center(
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: 200
                        ),
                        child: Text(
                          "Pedimos desculpas pelo ocorrido.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26,
                            color: AppColor.primary,
                            fontWeight: FontWeight.bold,
                            fontFamily: AppFont.UnimedSans
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10,),
                    Container(
                      constraints: BoxConstraints(
                        maxWidth: 280
                      ),
                      child: Text(
                        "A versão inicial do aplicativo Colabora ainda não oferece suporte para colaboradores com contrato PJ. Pedimos desculpas pelo inconveniente. Caso acredite que se trata de um erro, entre em contato com nossa equipe para verificação.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          color: AppColor.pantone7722C,
                          fontFamily: AppFont.UnimedSlab
                        ),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(
                width: double.maxFinite,
                child: ButtonAppComponent(
                  label: "Entrar em outra conta",
                  onPressed: () {
                    _authenticationService.logout();
                  },
                ),
              )
            ],
          ),
        )
      ),
    );
  }
}