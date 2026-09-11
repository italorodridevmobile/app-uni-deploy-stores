import 'package:flutter/material.dart';
import 'package:image_loader_flutter/image_loader_flutter.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../data/models/collaborator/item_club.model.dart';

class CardEnterpriseClub extends StatefulWidget {
  Function onPressed;
  EnterpriseClubModel data;
  CardEnterpriseClub({super.key, required this.onPressed, required this.data});

  @override
  State<CardEnterpriseClub> createState() => _CardEnterpriseClubState();
}

class _CardEnterpriseClubState extends State<CardEnterpriseClub> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(100),
      onTap: () {
        widget.onPressed();
      },
      child: Container(
        margin: EdgeInsets.only(left: 10, right: 10),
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
            placeHolderWidget: Icon(Icons.photo, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
