import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rive/rive.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/game/challenge_monthly.model.dart';
import '../../../../../routers/app_routers.dart';
import '../../../../utils/components/button_app.component.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../../../utils/extensions/date_time_extensions.dart';
import '../../../create-challenge/enums/status_challenge.enum.dart';
import '../detail_challenge.dart';

class CardChallenge extends StatefulWidget {
  final MonthlyChallengeModel data;
  final int index;
  final List<MonthlyChallengeModel> monthlyChallenges;

  const CardChallenge({
    super.key,
    required this.data,
    required this.index,
    required this.monthlyChallenges,
  });

  @override
  State<CardChallenge> createState() => _CardChallengeState();
}

class _CardChallengeState extends State<CardChallenge> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    if (widget.index == widget.monthlyChallenges.length - 1) {
      return Padding(
        padding: const EdgeInsets.only(
          left: 40,
          right: 40,
          top: 20,
          bottom: 20,
        ),
        child: Column(
          children: [
            const SizedBox(height: 30),

            allChallengesCompleted(widget.monthlyChallenges)
                ? InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Get.toNamed(RoutesApp.RECOMPENSAS);
                    },
                    child: const SizedBox(
                      width: 120,
                      height: 100,
                      child: RiveAnimation.asset(
                        'assets/animations/bau_coroa.riv',
                        fit: BoxFit.fill,
                      ),
                    ),
                  )
                : const SizedBox(
                    width: 120,
                    height: 100,
                    child: RiveAnimation.asset(
                      'assets/animations/bau_tesouro.riv',
                      fit: BoxFit.fill,
                    ),
                  ),

            const SizedBox(
              width: 300,
              height: 200,
              child: RiveAnimation.asset(
                'assets/animations/montanha.riv',
                fit: BoxFit.fill,
              ),
            ),
          ],
        ),
      );
    }

    final challenge = widget.data;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Card(
        elevation: 0,
        color: AppColor.highlight6.withAlpha(80),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColor.highlight6.withAlpha(40),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextAppComponent(
                        value: challenge.title.toString(),
                        fontWeight: FontWeight.w800,
                        color: AppColor.pantone7722C,
                        fontSize: 15,
                      ),
                    ),

                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColor.pantone348C,
                      size: 26,
                    ),
                  ],
                ),
              ),

              /// CONTENT
              if (_isExpanded) ...[
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildSectionTitle('Gestor'),
                      buildInfoText(challenge.managerName.toString()),
                      const SizedBox(height: 16),
                      buildSectionTitle('Status'),
                      buildStatusBadge(getStatus(challenge.status ?? '')),
                      const SizedBox(height: 16),
                      buildSectionTitle('Período para concluir'),
                      buildInfoText('${DateTimeExtensions.formatDate(challenge.dateInit.toString(), 'dd/MM/yyyy HH:mm')} ''até ''${DateTimeExtensions.formatDate(challenge.dateFinal.toString(), 'dd/MM/yyyy HH:mm')}'),
                      const SizedBox(height: 16),
                      buildSectionTitle('Pontos'),
                      Row(
                        children: [
                          const Icon(CupertinoIcons.heart_solid, color: AppColor.pantone348C),
                          const SizedBox(width: 6),
                          TextAppComponent( 
                            value: '${challenge.points} Pontos',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColor.pantone348C
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      buildSectionTitle('Participantes'),
                      const SizedBox(height: 8),
                      const Divider(color: AppColor.neutral2, height: 0),
                      buildListUsers(
                        context: context,
                        list: challenge.collaborators ?? [],
                        clearText: 'Nenhum participante cadastrado.',
                      ),
                      const Divider(color: AppColor.neutral2, height: 0),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: ButtonAppComponent(
                              label: "Ver detalhes",
                              color: AppColor.pantone382C,
                              textColor: AppColor.secondary,
                              padding: const EdgeInsets.all(0),
                              onPressed: () {
                                showDetailMonthlyChallenge(context, challenge);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSectionTitle(String title) {
    return TextAppComponent(
      value: title,
      fontSize: 14,
      color: AppColor.pantone7722C,
      fontWeight: FontWeight.w600,
      fontFamily: AppFont.UnimedSlab,
    );
  }

  Widget buildInfoText(String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColor.neutral2, width: 1),
        ),
        child: TextAppComponent(
          value: value,
          fontSize: 15,
          color: AppColor.neutral1,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget buildStatusBadge(String status) {
    final isFinished = status.toLowerCase() == 'concluído';

    final color = isFinished ? AppColor.statusBem : AppColor.statusMal;

    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget buildListUsers({
    required BuildContext context,
    required List<MonthlyChallengeUserModel> list,
    required String clearText,
  }) {
    return list.isNotEmpty
        ? Container(
            height: 250,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: list.length,
              itemBuilder: (context, index) {
                final data = list[index];

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColor.pantone382C.withAlpha(60),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        TextAppComponent(
                          value: data.userName.length > 25
                              ? '${data.userName.substring(0, 25)}...'
                              : data.userName,
                          color: AppColor.pantone7722C,
                          fontWeight: FontWeight.w600,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          )
        : Padding(
            padding: const EdgeInsets.all(16),
            child: TextAppComponent(value: clearText),
          );
  }

  String getStatus(String status) {
    switch (status) {
      case StatusCreateChallengeEnum.CONCLUIDO:
        return 'Concluído';

      case StatusCreateChallengeEnum.INICIAR:
        return 'Em andamento';

      default:
        return 'Pendente';
    }
  }

  bool allChallengesCompleted(List<MonthlyChallengeModel> challenges) {
    final filteredChallenges = challenges
        .where((c) => c.status != null)
        .toList();

    if (filteredChallenges.isEmpty) {
      return false;
    }

    return filteredChallenges.every(
      (challenge) => challenge.status == StatusCreateChallengeEnum.CONCLUIDO,
    );
  }

  void showDetailMonthlyChallenge(
    BuildContext context,
    MonthlyChallengeModel data,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailChallengeModal(data: data)),
    );
  }
}
