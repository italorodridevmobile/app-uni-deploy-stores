import 'package:flutter/material.dart';

import '../../../../../data/models/collaborator/item_club.model.dart';
import 'club_image.dart';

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
          child: ClubImage(data: widget.data, size: 80),
        ),
      ),
    );
  }
}
