import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/data/models/game/historic_points.model.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/date_time_extensions.dart';
import 'package:flutter/material.dart';

import '../../../../../config/fonts/fonts.dart';

class CardsListPoints extends StatelessWidget {
  final List<HistoricPointsModel> points;
  final int numberItems;

  /// Quando `true`, a lista rola por conta própria (scroll infinito) em vez de
  /// herdar a rolagem do pai.
  final bool paginated;

  /// Exibe um indicador de carregamento no rodapé enquanto a próxima página
  /// do histórico é buscada.
  final bool isLoadingMore;

  const CardsListPoints({
    super.key,
    required this.points,
    required this.numberItems,
    this.paginated = false,
    this.isLoadingMore = false,
  });

  Widget _buildCard({required HistoricPointsModel point}) {
    return Container(
      margin: EdgeInsets.only(bottom: 8, top: 8),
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
                      height: 25,
                      width: 25,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        color: AppColor.pantone382C,
                      ),
                      child: Icon(Icons.check, color: AppColor.pantone7722C, size: 13)
                    ),
                    Expanded(
                      child: Column(
                        spacing: 2,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            point.reason.toString(),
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
                              point.timestamp.toString(),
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
                  Icon(Icons.add, size: 20, color: AppColor.pantone348C),
                  Text(
                    point.amount.toString(),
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
      shrinkWrap: !paginated,
      physics: paginated
          ? const AlwaysScrollableScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      itemCount: numberItems + (isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= numberItems) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: CircularProgressIndicator(color: AppColor.pantone348C),
            ),
          );
        }
        final data = points[index];
        return _buildCard(point: data);
      },
    );
  }
}
