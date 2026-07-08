import 'dart:io';

import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/game/conquest/controller/conquest.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/game/conquest/enums/type_conquest.enum.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/avatar_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/text_app.component.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../../data/models/game/conquest.model.dart';
import '../../../../utils/components/toolbars/toolbar_app.component.dart';
import '../../../../utils/extensions/convert.extencion.dart';

class ViewConquestModal extends StatefulWidget {
  final File? image;
  final ConquestModel data;
  final ConquestController controller;

  const ViewConquestModal({
    super.key,
    required this.image,
    required this.data,
    required this.controller,
  });

  @override
  State<ViewConquestModal> createState() => _ViewConquestModalState();
}

class _ViewConquestModalState extends State<ViewConquestModal> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: Size(double.infinity, 0),
          child: ToolbarAppComponent(
            showMenu: false,
            onPressedMenu: () {
              Navigator.of(context).pop();
            },
            title: "Detalhes",
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: EdgeInsetsGeometry.all(10),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsetsGeometry.only(left: 10, right: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextAppComponent(
                          value: widget.data.title.toString(),
                          fontFamily: AppFont.UnimedSlab,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: AppColor.pantone348C,
                        ),
                        SizedBox(width: 8),
                
                      ],
                    ),
                  ),
                  SizedBox(height: 8),
                  Padding(
                    padding: EdgeInsetsGeometry.only(left: 10, right: 10),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 300,
                          child: TextAppComponent(
                            value: widget.data.description.toString(),
                            fontFamily: AppFont.UnimedSans,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColor.pantone7722C,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  widget.data.type == TypeConquestEnum.certificado.key
                      ? RotatedBox(
                          quarterTurns: 1,
                          child: widget.image == null 
                          ? Padding(
                            padding: const EdgeInsets.only(left: 50),
                            child: Center(
                              child: Text(
                                "Não foi possivel carregar o documento",
                                style: TextStyle(
                                  color: AppColor.dark,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          )
                          : Image.file(widget.image!, width: 650),
                        )
                      : Padding(
                          padding: EdgeInsets.only(top: 50),
                          child: AvatarAppComponent(
                            imageFile: widget.image,
                            radius: 100,
                            borderColor: AppColor.pantone7722C,
                          ),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<File> convertFile(String file) async {
    final image = await ConvertData.base64ToFile(
      file,
      '${DateTime.now().millisecondsSinceEpoch}.jpg',
    );

    return image!;
  }
}
