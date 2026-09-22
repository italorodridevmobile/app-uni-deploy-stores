import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/collaborator/item_club.model.dart';
import '../../../../utils/components/text_app.component.dart';
import 'club_image.dart';

class CardItemClub extends StatelessWidget {
  Function onPressed;
  EnterpriseClubModel data;

  CardItemClub({super.key, required this.onPressed, required this.data});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        onPressed();
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 10, top: 8),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColor.pantone348C.withAlpha(30),
            borderRadius: BorderRadius.all(Radius.circular(25)),
          ),
          child: Padding(
            padding: EdgeInsetsGeometry.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsetsGeometry.all(8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: ClubImage(data: data, size: 80),
                      ),
                    ),
                    TextComponent(
                      value: 'Ver detalhes',
                      fontWeight: FontWeight.w800,
                      color: AppColor.pantone348C,
                      fontFamily: AppFont.UnimedSans,
                      fontSize: 12,
                    ),
                  ],
                ),
                SizedBox(width: 8),
                SizedBox(
                  width: 200,
                  child: TextAppComponent(
                    value: data.nome,
                    fontWeight: FontWeight.w800,
                    color: AppColor.pantone7722C,
                    fontFamily: AppFont.UnimedSans,
                    fontSize: 16,
                  ),
                ),
                Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
