import 'dart:convert';
import 'dart:typed_data';

import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/data/models/game/historic_balance.model.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/date_time_extensions.dart';
import 'package:flutter/material.dart';

import '../../../../../config/fonts/fonts.dart';

class CardsListPoints extends StatelessWidget {
  final List<HistoricBalanceModel> points;
  final int numberItems;

  const CardsListPoints({
    super.key,
    required this.points,
    required this.numberItems,
  });

  Widget _buildCard({required HistoricBalanceModel point}) {
    Uint8List? iconBytes = point.icon == null
        ? null
        : base64Decode(point.icon!);

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
          decoration: BoxDecoration(
            color: AppColor.neutral4,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  spacing: 10,
                  children: [
                    Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        color: AppColor.highlight4,
                      ),
                      child: iconBytes == null
                          ? null
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: Image.memory(iconBytes, fit: BoxFit.cover),
                            ),
                    ),
                    Expanded(
                      child: Column(
                        spacing: 2,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            point.title,
                            maxLines: 2,
                            style: TextStyle(
                              color: AppColor.highlight9,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              fontFamily: AppFont.UnimedSlab,
                            ),
                          ),
                          Text(
                            DateTimeExtensions.formatDate(
                              point.purchaseDate.toString(),
                              'dd/MM/yyyy HH:mm',
                            ),
                            style: TextStyle(
                              color: AppColor.highlight10,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              fontFamily: AppFont.UnimedSans,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Row(
                children: [
                  Icon(Icons.arrow_drop_down, size: 20, color: AppColor.danger),
                  Text(
                    point.totalValue.toString(),
                    style: TextStyle(
                      color: AppColor.dark,
                      fontSize: 16,
                      fontFamily: AppFont.UnimedSans,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: numberItems,
      itemBuilder: (context, index) {
        final data = points[index];
        return _buildCard(point: data);
      },
    );
  }
}
