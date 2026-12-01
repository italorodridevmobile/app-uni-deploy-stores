import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/collaborator/colleague.model.dart';
import '../../../../utils/components/tier_badge.component.dart';

/// Card que fica no lugar do "grid de fotos": posição, pontos e nível.
class RankingCardComponent extends StatelessWidget {
  const RankingCardComponent({super.key, required this.ranking});

  final ColleagueRankingModel ranking;

  @override
  Widget build(BuildContext context) {
    final medal = TierMedal.fromKey(ranking.level);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.neutral5,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.neutral3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ranking',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: AppFont.UnimedSlab,
                    fontWeight: FontWeight.w700,
                    color: AppColor.pantone7722C,
                  ),
                ),
              ),
              TierBadgeComponent(level: ranking.level, large: true),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: _stat(
                  value: '${ranking.position}º',
                  label: 'posição geral',
                ),
              ),
              Container(width: 1, height: 40, color: AppColor.neutral3),
              Expanded(
                child: _stat(value: '${ranking.balance}', label: 'pontos'),
              ),
            ],
          ),
          if (ranking.nextLevel != null && ranking.nextLevelPoints != null)
            _progress(medal),
          if (ranking.nextLevel == null && ranking.level != null)
            Text(
              'Nível máximo alcançado',
              style: TextStyle(
                fontSize: 13,
                fontFamily: AppFont.UnimedSans,
                color: medal.color,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  Widget _stat({required String value, required String label}) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 26,
            fontFamily: AppFont.UnimedSlab,
            fontWeight: FontWeight.w700,
            color: AppColor.highlight9,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontFamily: AppFont.UnimedSans,
            color: AppColor.neutral1,
          ),
        ),
      ],
    );
  }

  Widget _progress(TierMedal current) {
    final next = TierMedal.fromKey(ranking.nextLevel);
    final target = ranking.nextLevelPoints!;
    final value = target <= 0 ? 0.0 : (ranking.balance / target).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 8,
            backgroundColor: AppColor.neutral3,
            color: next.color,
          ),
        ),
        Text(
          'Faltam ${ranking.pointsToNextLevel} pontos para ${next.label}',
          style: TextStyle(
            fontSize: 12,
            fontFamily: AppFont.UnimedSans,
            color: AppColor.neutral1,
          ),
        ),
      ],
    );
  }
}
