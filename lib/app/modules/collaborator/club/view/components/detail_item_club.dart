import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_loader_flutter/image_loader_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/collaborator/item_club.model.dart';
import '../../../../../routers/app_routers.dart';
import '../../../../utils/components/button_app.component.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../../../utils/components/toolbars/toolbar_app.component.dart';

class DetailItemClub extends StatefulWidget {
  EnterpriseClubModel data;

  DetailItemClub({super.key, required this.data});

  @override
  State<DetailItemClub> createState() => _DetailItemClubState();
}

class _DetailItemClubState extends State<DetailItemClub> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            showMenu: false,
            onPressedMenu: () {},
            title: "Detalhes",
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(left: 16, right: 16),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColor.neutral2),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: EdgeInsetsGeometry.all(8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: ImageLoaderFlutterWidgets(
                                onTap: false,
                                circle: false,
                                radius: 100,
                                image: widget.data.bg.toString(),
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                borderColor: AppColor.pantone348C,
                                bgColor: Colors.white,
                                placeHolderWidget: Icon(
                                  Icons.photo,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 200,
                            child: TextAppComponent(
                              value: widget.data.nome,
                              fontWeight: FontWeight.w800,
                              color: AppColor.pantone7722C,
                              fontFamily: AppFont.UnimedSlab,
                              fontSize: 22,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      SizedBox(
                        width: 250,
                        child: ButtonStylizedOutlineAppComponent(
                          label: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(CupertinoIcons.qrcode, size: 25),
                              SizedBox(width: 8),
                              TextAppComponent(
                                value: 'Apresentar cartão',
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(0),
                          onPressed: () async {
                            Get.toNamed(RoutesApp.MEUS_DADOS);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  height: 300,
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColor.neutral2),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i in widget.data.beneficios)
                          TextAppComponent(
                            value: i,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: AppColor.neutral1,
                          ),
                        SizedBox(height: 30),
                        if (widget.data.contatos != null)
                          TextAppComponent(
                            value:
                                'Para mais informações entre em contato com o parceiro nos telefones: ',
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: AppColor.neutral1,
                          ),
                        if (widget.data.contatos != null)
                          for (var i in widget.data.contatos!)
                            TextAppComponent(
                              value: i,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColor.pantone7722C,
                            ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    TextAppComponent(
                      value: 'Como utilizar?',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColor.pantone348C,
                    ),
                  ],
                ),
                SizedBox(height: 8),
                TextAppComponent(
                  value:
                      'Para aproveitar todos os benefícios, basta apresentar à empresa parceira a sua carteirinha (física ou digital), um documento oficial com foto e o seu crachá de colaborador.',
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: AppColor.neutral1,
                ),
                SizedBox(height: 16),
                if (widget.data.contatos != null)
                  for (var i in widget.data.contatos!)
                    Container(
                      margin: EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: ButtonStylizedAppComponent(
                              label: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(CupertinoIcons.phone_circle, size: 25),
                                  SizedBox(width: 8),
                                  TextAppComponent(
                                    value: i,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ],
                              ),
                              color: AppColor.pantone348C,
                              padding: const EdgeInsets.all(0),
                              onPressed: () async {
                                openWhatsApp(i);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: ButtonStylizedAppComponent(
                        label: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(CupertinoIcons.globe, size: 25),
                            SizedBox(width: 8),
                            TextAppComponent(
                              value: 'Ver instagram',
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ],
                        ),
                        color: AppColor.pantone348C,
                        padding: const EdgeInsets.all(0),
                        onPressed: () async {
                          final cleanUser = widget.data.instagram
                              .toString()
                              .replaceAll('@', '')
                              .trim();
                          final url = 'https://instagram.com/$cleanUser';
                          openLink(url);
                        },
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: ButtonStylizedAppComponent(
                        label: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(CupertinoIcons.map, size: 25),
                            SizedBox(width: 8),
                            TextAppComponent(
                              value: 'Ver como chegar',
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ],
                        ),
                        color: AppColor.pantone348C,
                        padding: const EdgeInsets.all(0),
                        onPressed: () async {
                          openMaps(widget.data.nome);
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openWhatsApp(String phone) async {
    final url =
        "https://wa.me/+55${phone.replaceAll(RegExp(r'[-()]'), '').trim()}";
    await openLink(url);
  }

  Future<void> openMaps(String placeName) async {
    final query = Uri.encodeComponent(placeName);
    final url = "https://www.google.com/maps/search/?api=1&query=$query";
    await openLink(url);
  }

  Future<void> openLink(url) async {
    await launchUrl(Uri.parse(url));
  }
}
