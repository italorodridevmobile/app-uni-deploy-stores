import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:flutter/material.dart';

import '../../enums/level_ranking.enum.dart';

class RankingLinearProgress extends StatelessWidget {
  final int currentValue;
  final List<LevelRankingEnum> steps;
  final double height;

  const RankingLinearProgress({
    super.key,
    required this.currentValue,
    required this.steps,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedSteps = [...steps]
      ..sort((a, b) => a.minPoints.compareTo(b.minPoints));

    final progress = _calculateProgress(sortedSteps);

    return Column(
      children: [
        Stack(
          alignment: Alignment.centerLeft,
          children: [
            // Linha de fundo
            Container(
              height: height,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColor.neutral2,
                borderRadius: BorderRadius.circular(height),
              ),
            ),

            // Linha preenchida
            FractionallySizedBox(
              widthFactor: progress,
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: _currentColor(sortedSteps),
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
            ),

            // Steps
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: sortedSteps.map((step) {
                final reached = currentValue >= step.minPoints;

                return _StepIndicator(step: step, reached: reached);
              }).toList(),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: sortedSteps.map((step) {
            return Text(
              step.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: currentValue >= step.minPoints
                    ? step.color
                    : AppColor.neutral2,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  double _calculateProgress(List<LevelRankingEnum> steps) {
    if (steps.length == 1) {
      return currentValue >= steps.first.minPoints ? 1 : 0;
    }

    if (currentValue <= steps.first.minPoints) {
      return 0;
    }

    if (currentValue >= steps.last.minPoints) {
      return 1;
    }

    for (int i = 0; i < steps.length - 1; i++) {
      final currentStep = steps[i];
      final nextStep = steps[i + 1];

      if (currentValue >= currentStep.minPoints &&
          currentValue < nextStep.minPoints) {
        final range = nextStep.minPoints - currentStep.minPoints;
        final current = currentValue - currentStep.minPoints;

        final localProgress = current / range;

        final segmentSize = 1 / (steps.length - 1);

        return (i * segmentSize) + (localProgress * segmentSize);
      }
    }

    return 0;
  }

  Color _currentColor(List<LevelRankingEnum> steps) {
    for (int i = steps.length - 1; i >= 0; i--) {
      if (currentValue >= steps[i].minPoints) {
        return steps[i].color;
      }
    }

    return steps.first.color;
  }
}

class _StepIndicator extends StatelessWidget {
  final LevelRankingEnum step;
  final bool reached;

  const _StepIndicator({required this.step, required this.reached});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColor.pantone7722C,
        border: Border.all(color: AppColor.pantone7722C, width: 2),
      ),
      child: reached
          ? const Icon(Icons.check, size: 12, color: Colors.white)
          : null,
    );
  }
}
