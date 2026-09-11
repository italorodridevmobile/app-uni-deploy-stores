import 'package:app_colabora_unimedjp/app/data/models/game/checkin_historic.model.dart';

import '../../../../data/models/game/checkin_merge.model.dart';
import '../enums/status_emotion_checkin.enum.dart';

abstract class MergeCheckin {
  static List<DateTime> getDaysInMonth(int year, int month) {
    // Primeiro dia do mês
    final firstDay = DateTime(year, month, 1);

    // Primeiro dia do próximo mês
    final firstDayNextMonth = DateTime(year, month + 1, 1);

    // Último dia do mês = um dia antes do primeiro do próximo
    final lastDay = firstDayNextMonth.subtract(const Duration(days: 1));

    // Quantidade de dias no mês
    final totalDays = lastDay.day;

    // Gerando todas as datas
    return List.generate(totalDays, (index) {
      return DateTime(year, month, index + 1);
    });
  }

  static List<CheckInMergedModel> mergeCheckIns(
    List<CheckInHistoricModel> checkIns,
  ) {
    if (checkIns.isNotEmpty) {
      // Add dias anteriores do mês que o usuário não marcou
      DateTime currentDate = DateTime.now();
      DateTime date = DateTime.parse(checkIns[0].dateTime.toString());
      List<DateTime> datesMonth = getDaysInMonth(date.year, date.month);

      for (var i in datesMonth) {
        if (i.day < currentDate.day) {
          checkIns.add(
            CheckInHistoricModel(
              dateTime: i.toString(),
              physicalStatus: StatusEmotionCheckInEnum.inexistente.key,
              emotionalStatus: StatusEmotionCheckInEnum.inexistente.key,
              exists: false,
            ),
          );
        }
      }
    }

    // Ordena cronologicamente
    final sorted = [...checkIns]
      ..sort(
        (a, b) => DateTime.parse(
          a.dateTime.toString(),
        ).compareTo(DateTime.parse(b.dateTime.toString())),
      );

    final Map<String, CheckInMergedModel> grouped = {};

    for (var c in sorted) {
      final dt = DateTime.parse(c.dateTime.toString());

      // Chave SOMENTE pela data (yyyy-MM-dd)
      final dateKey =
          '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

      // Rótulo "28 ago."
      final dateLabel = getMonth(dt.toIso8601String());

      // Segunda
      final dayLabel = getWeekDay(dateKey);

      // Cria grupo do dia se não existir
      grouped.putIfAbsent(
        dateKey,
        () => CheckInMergedModel(
          date: dt,
          dateLabel: '$dayLabel - $dateLabel',
          checkInInit: '',
          checkInFinal: '',
          dateKey: dateKey,
          physicalStatusInit: StatusEmotionCheckInEnum.inexistente.key,
          physicalStatusFinal: StatusEmotionCheckInEnum.inexistente.key,
          emotionalStatusInit: StatusEmotionCheckInEnum.inexistente.key,
          emotionalStatusFinal: StatusEmotionCheckInEnum.inexistente.key,
          isSunday: isSunday(dateKey),
        ),
      );

      final current = grouped[dateKey]!;

      if (c.type == TypeMotionCheckInEnum.entrada.label) {
        // Primeira entrada do dia
        final newCheckInInit = current.checkInInit.isEmpty
            ? getHour(dt.toIso8601String())
            : current.checkInInit;

        grouped[dateKey] = CheckInMergedModel(
          date: dt,
          dateLabel: '$dayLabel - $dateLabel',
          checkInInit: newCheckInInit,
          checkInFinal: current.checkInFinal,
          dateKey: dateKey,
          emotionalStatusInit: c.emotionalStatus,
          emotionalStatusFinal: current.emotionalStatusFinal,
          physicalStatusInit: c.physicalStatus,
          physicalStatusFinal: current.physicalStatusFinal,
          isSunday: isSunday(dateKey),
          exists: c.exists,
        );
      } else if (c.type == TypeMotionCheckInEnum.saida.label) {
        // Última saída do dia
        grouped[dateKey] = CheckInMergedModel(
          date: dt,
          dateLabel: '$dayLabel - $dateLabel',
          checkInInit: current.checkInInit,
          checkInFinal: getHour(dt.toIso8601String()),
          dateKey: dateKey,
          emotionalStatusInit: current.emotionalStatusInit,
          emotionalStatusFinal: c.emotionalStatus,
          physicalStatusInit: current.physicalStatusInit,
          physicalStatusFinal: c.physicalStatus,
          isSunday: isSunday(dateKey),
          exists: c.exists,
        );
      }
    }

    final result = grouped.values.toList()
      ..sort((a, b) => b.dateKey.compareTo(a.dateKey)); // mais novo primeiro

    return result;
  }

  static bool isSunday(String dateKey) {
    return DateTime.parse(dateKey).weekday == DateTime.sunday;
  }

  static String getHour(String isoDate) {
    final data = DateTime.parse(isoDate);
    final hh = data.hour.toString().padLeft(2, '0');
    final mm = data.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  static String getMonth(String isoDate) {
    final data = DateTime.parse(isoDate);
    const months = [
      "jan.",
      "fev.",
      "mar.",
      "abr.",
      "mai.",
      "jun.",
      "jul.",
      "ago.",
      "set.",
      "out.",
      "nov.",
      "dez.",
    ];
    final month = months[data.month - 1];
    return "${data.day} $month";
  }

  static String getWeekDay(String dateKey) {
    final dt = DateTime.parse(dateKey);

    const weekDays = [
      "Segunda",
      "Terça",
      "Quarta",
      "Quinta",
      "Sexta",
      "Sábado",
      "Domingo",
    ];

    // weekday começa em 1 (segunda) até 7 (domingo)
    return weekDays[dt.weekday - 1];
  }
}
