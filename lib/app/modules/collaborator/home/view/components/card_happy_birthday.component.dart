import 'dart:convert';

import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/text_app.component.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../../../../data/models/collaborator/collaborator_birthday.model.dart';

class CardHappyBirthdayComponent extends StatefulWidget {
  CollaboratorBirthDayModel data;
  CardHappyBirthdayComponent({super.key, required this.data});

  @override
  State<CardHappyBirthdayComponent> createState() =>
      _CardHappyBirthdayComponentState();
}

class _CardHappyBirthdayComponentState
    extends State<CardHappyBirthdayComponent> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => buildModalBirthday(
        name: widget.data.nomeUsuario.toString(),
        sector: widget.data.setorNome.toString(),
        photo: widget.data.photo.toString(),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColor.pantone382C,
                  AppColor.pantone348C,
                  AppColor.pantone7722C,
                ],
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: CircleAvatar(
                radius: 32,
                backgroundImage: MemoryImage(
                  base64Decode(
                    widget.data.photo!.contains(',')
                        ? widget.data.photo!.split(',').last
                        : widget.data.photo!,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 80,
            child: Text(
              widget.data.nomeUsuario.toString(),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFamily: AppFont.UnimedSlab,
                color: AppColor.pantone7722C,
              ),
            ),
          ),
          TextAppComponent(
            value: widget.data.setorNome.toString().length > 8
                ? '${widget.data.setorNome.toString().substring(0, 10)}...'
                : widget.data.setorNome.toString(),
            fontSize: 10,
            color: AppColor.neutral2,
          ),
        ],
      ),
    );
  }
}

void buildModalBirthday({
  required String name,
  required String sector,
  required String photo,
}) {
  showModalBottomSheet(
    context: Get.context!,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Container(
        height: 600,
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: Lottie.asset(
                'assets/animations/confetti.json',
                fit: BoxFit.cover,
                repeat: true,
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          AppColor.pantone382C,
                          AppColor.pantone348C,
                          AppColor.pantone7722C,
                        ],
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 58,
                      backgroundColor: Colors.white,
                      backgroundImage: MemoryImage(
                        base64Decode(
                          photo.contains(',') ? photo.split(',').last : photo,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextAppComponent(
                    value: name,
                    textAlign: TextAlign.center,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColor.pantone348C,
                    fontFamily: AppFont.UnimedSlab,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    sector,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    '🎂 Hoje é aniversário de ${name}! '
                    'Desejamos muita felicidade, saúde e '
                    'momentos incríveis! 🥳',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF245C50),
                    ),
                  ),
                ],
              ),
            ),

            Positioned(
              top: 12,
              right: 12,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      );
    },
  );
}
