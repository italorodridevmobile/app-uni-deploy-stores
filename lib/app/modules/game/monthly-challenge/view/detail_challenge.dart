import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/game/monthly-challenge/view/components/toolbar_detail_challenge.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/date_time_extensions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../data/models/game/challenge_monthly.model.dart';
import '../../../utils/components/text_app.component.dart';
import '../../create-challenge/enums/status_challenge.enum.dart';

class DetailChallengeModal extends StatefulWidget {
  final MonthlyChallengeModel data;

  const DetailChallengeModal({super.key, required this.data});

  @override
  State<DetailChallengeModal> createState() => _DetailChallengeModalState();
}

class _DetailChallengeModalState extends State<DetailChallengeModal> {
  @override
  Widget build(BuildContext context) {
    final challenge = widget.data;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            ToolbarDetailChallengeComponent(
              urlImage: challenge.photo.toString(),
              title: challenge.title.toString().length > 45
                  ? '${challenge.title.toString().substring(0, 45)}...'
                  : challenge.title.toString(),
            ),
            Divider(height: 0, color: AppColor.medium),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildSectionTitle('Gestor'),
                    buildInfoText(challenge.managerName.toString()),
                    const SizedBox(height: 12),
                    buildSectionTitle('Status'),
                    buildStatusBadge(getStatus(challenge.status!)),
                    const SizedBox(height: 12),
                    buildSectionTitle('Objetivo da meta'),
                    buildInfoText(challenge.objective.toString()),
                    const SizedBox(height: 12),
                    buildSectionTitle('Detalhes da meta'),
                    buildInfoText(challenge.rules.toString()),
                    const SizedBox(height: 12),
                    buildSectionTitle('Período para concluir'),
                    buildInfoText('${DateTimeExtensions.formatDate(challenge.dateInit.toString(), 'dd/MM/yyyy HH:mm')} até ${DateTimeExtensions.formatDate(challenge.dateFinal.toString(), 'dd/MM/yyyy HH:mm')}'),
                    const SizedBox(height: 12),
                    buildSectionTitle('Pontos'),
                    Row(
                      children: [
                        Icon(CupertinoIcons.heart_solid, color: AppColor.pantone348C),
                        const SizedBox(width: 6),
                        Text(
                          '${challenge.points} Pontos',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColor.pantone348C,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    buildSectionTitle('Participantes'),
                    SizedBox(height: 8),
                    const Divider(color: AppColor.neutral2, height: 0),
                    buildListUsers(
                      context: context,
                      list: challenge.collaborators!,
                      clearText: 'Nenhum participante cadastrado.',
                    ),
                    const Divider(color: AppColor.neutral2, height: 0),
                  ],
                ),
              ),
            ),
          ],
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
            margin: EdgeInsets.only(left: 8, right: 8),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: list.length,
              itemBuilder: (context, index) {
                final data = list[index];
                return Container(
                  margin: EdgeInsets.only(bottom: 10, top: 10),
                  decoration: BoxDecoration(
                    color: AppColor.pantone382C.withAlpha(60),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: EdgeInsetsGeometry.all(8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
            padding: EdgeInsetsGeometry.all(16),
            child: TextAppComponent(value: clearText),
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
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          border: Border.all(color: AppColor.neutral2, width: 1.0),
        ),
        child: TextAppComponent(
          value: value,
          fontSize: 16,
          color: AppColor.neutral1,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget buildStatusBadge(String status) {
    final isFinished =
        status.toLowerCase() == StatusCreateChallengeEnum.CONCLUIDO;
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
}
