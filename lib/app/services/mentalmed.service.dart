import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/colors/colors.dart';
import '../data/models/collaborator/benefit_mentalmed.model.dart';
import '../modules/utils/components/alerts/popup_app.component.dart';
import '../modules/utils/components/alerts/popup_custom.component.dart';
import '../modules/utils/components/button_app.component.dart';
import '../modules/utils/components/text_app.component.dart';

class MentalMedService extends GetxService {
  Future<MentalMedService> init() async {
    return this;
  }

  static const String contactHospitalar = '+5583991551662';
  static const String contactOutros = '+5583991234614';

  static const String contactKey = 'mental_med_contact';

  List<BenefitMentalMedModel> benefitsMental = [
    BenefitMentalMedModel(
      id: 0,
      title: 'Espaço seguro de acolhimento',
      description: 'Disponível em todas as unidades',
    ),
    BenefitMentalMedModel(
      id: 1,
      title: 'Escuta psicológica qualificada',
      description: 'Disponível em todas as unidades',
    ),
  ];

  List<BenefitMentalMedModel> benefitsPhysic = [
    BenefitMentalMedModel(
      id: 0,
      img: 'assets/images/auriculoterapia.webp',
      title: 'Auriculoterapia',
      description:
          'Serviço ofertado mediante disponibilidade das instituições de ensino. Os serviços serão alinhados diretamente com cada gestor da sua área.',
    ),
    BenefitMentalMedModel(
      id: 1,
      img: 'assets/images/massoterapia.jpg',
      title: 'Massoterapia',
      description:
          'Serviço ofertado mediante disponibilidade das instituições de ensino. Os serviços serão alinhados diretamente com cada gestor da sua área.',
    ),
    BenefitMentalMedModel(
      id: 2,
      img: 'assets/images/ventosaterapia.png',
      title: 'Ventosaterapia',
      description:
          'Serviço ofertado mediante disponibilidade das instituições de ensino. Os serviços serão alinhados diretamente com cada gestor da sua área.',
    ),
    BenefitMentalMedModel(
      id: 3,
      img: 'assets/images/ginasticalaboral.jpg',
      title: 'Ginástica Laboral',
      description:
          'Serviço ofertado mediante disponibilidade das instituições de ensino. Os serviços serão alinhados diretamente com cada gestor da sua área.',
    ),
    BenefitMentalMedModel(
      id: 4,
      img: 'assets/images/aromaterapia.png',
      title: 'Aromaterapia',
      description:
          'Serviço ofertado mediante disponibilidade das instituições de ensino. Os serviços serão alinhados diretamente com cada gestor da sua área.',
    ),
  ];

  Future<void> clearSavedContact() async {
    SharedPreferences sp = await SharedPreferences.getInstance();
    await sp.remove(contactKey);
  }

  Future<void> callWhatsapp(String service) async {
    SharedPreferences sp = await SharedPreferences.getInstance();
    final contact = sp.getString(contactKey);

    if (contact == null) {
      await showPopupSelectContact();
      return;
    }

    final message =
        'Olá, gostaria de agendar *$service*. Poderia, por gentileza, me informar as datas e horários disponíveis nos próximos dias?';

    final androidUrl =
        'whatsapp://send?phone=$contact&text=${Uri.encodeComponent(message)}';

    final iosUrl =
        'https://wa.me/$contact?text=${Uri.encodeComponent(message)}';

    try {
      if (Platform.isIOS) {
        await launchUrl(Uri.parse(iosUrl));
      } else {
        await launchUrl(Uri.parse(androidUrl));
      }
    } catch (_) {}
  }

  Future<void> showPopupSelectContact() async {
    SharedPreferences sp = await SharedPreferences.getInstance();
    final contactSelected = sp.getString(contactKey);

    if (contactSelected != null) return;

    await PopupCustomComponent.show(
      Get.context!,
      titleText: "Selecione seu local de atendimento",
      contentText: "Selecione abaixo o local onde você está alocado.",
      children: [
        ButtonModalAppComponent(
          onPressed: () async {
            await _saveContact(contactHospitalar);
            Navigator.pop(Get.context!);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(width: 5),
              TextAppComponent(
                value: "Unid. Hospitalares",
                color: Colors.white,
                fontSize: 14,
              ),
            ],
          ),
        ),
        SizedBox(height: 20),
        ButtonModalAppComponent(
          onPressed: () async {
            await _saveContact(contactOutros);
            Navigator.pop(Get.context!);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(width: 5),
              TextAppComponent(
                value: "Outros locais",
                color: Colors.white,
                fontSize: 14,
              ),
            ],
          ),
        ),
        SizedBox(height: 20),
        ButtonModalOutlineAppComponent(
          onPressed: () {
            Navigator.pop(Get.context!);
          },
          child: TextAppComponent(
            value: "Voltar",
            color: AppColor.pantone348C,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 20),
      ],
    );
  }

  showAlertManager(BuildContext context) async {
    await PopupAppComponent.show(
      context,
      imageUrl: '',
      titleText: 'Agende com seu gestor',
      contentText:
          'Esse serviço só pode ser solicitado com agendamento prévio do gestor, entre em contato com seu gestor para saber mais.',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.neutral1,
      fontSizeTitle: 18,
      titleButton: 'Entendi',
      onPressedConfirm: () {},
    );
  }

  Future<void> _saveContact(String contact) async {
    SharedPreferences sp = await SharedPreferences.getInstance();
    await sp.setString(contactKey, contact);
  }
}
