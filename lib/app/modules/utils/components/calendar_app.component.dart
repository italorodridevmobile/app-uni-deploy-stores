import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

class CalendarPickerAppComponent extends StatefulWidget {
  final List<DateTime> blockedDates;
  final List<DateTime> unavailableHours;
  final bool showHour;
  final Function(DateTime selectedDate, DateTime? fullDateTime, bool isBlocked)
  onConfirm;
  Function onChangeMonth;
  Function onChangeYear;

  CalendarPickerAppComponent({
    super.key,
    required this.blockedDates,
    required this.unavailableHours,
    required this.showHour,
    required this.onConfirm,
    required this.onChangeMonth,
    required this.onChangeYear,
  });

  @override
  State<CalendarPickerAppComponent> createState() =>
      _CalendarPickerAppComponentState();
}

class _CalendarPickerAppComponentState
    extends State<CalendarPickerAppComponent> {
  DateTime? _selectedDay;
  DateTime? _selectedFullDateTime;
  int indexMonth = 0;
  CalendarController _calendarController = CalendarController();

  List<DateTime> _generateAvailableSlots(DateTime date) {
    List<DateTime> slots = [];
    DateTime start = DateTime(date.year, date.month, date.day, 8, 0);
    DateTime end = DateTime(date.year, date.month, date.day, 18, 0);

    while (start.isBefore(end)) {
      bool isBooked = widget.unavailableHours.any(
        (uh) =>
            uh.year == start.year &&
            uh.month == start.month &&
            uh.day == start.day &&
            uh.hour == start.hour &&
            uh.minute == start.minute,
      );
      if (!isBooked) slots.add(start);
      start = start.add(const Duration(minutes: 30));
    }

    return slots;
  }

  void _openTimePicker(DateTime date) {
    final availableSlots = _generateAvailableSlots(date);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Horários disponíveis para ${date.day}/${date.month}",
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: AppColor.pantone348C,
                ),
              ),
              const SizedBox(height: 15),
              availableSlots.isEmpty
                  ? const Center(
                      child: Text("Nenhum horário disponível para este dia."),
                    )
                  : Flexible(
                      child: GridView.builder(
                        shrinkWrap: true,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              childAspectRatio: 2.2,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                        itemCount: availableSlots.length,
                        itemBuilder: (context, index) {
                          final slot = availableSlots[index];
                          return InkWell(
                            onTap: () {
                              setState(() => _selectedFullDateTime = slot);
                              Navigator.pop(context);
                              widget.onConfirm(date, slot, false);
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColor.pantone382C.withAlpha(60),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColor.pantone7722C,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                "${slot.hour}:${slot.minute.toString().padLeft(2, '0')}",
                                style: const TextStyle(
                                  color: AppColor.pantone7722C,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  String _getMonthName(DateTime date) {
    const months = [
      '',
      'Jan',
      'Fev',
      'Mar',
      'Abr',
      'Mai',
      'Jun',
      'Jul',
      'Ago',
      'Set',
      'Out',
      'Nov',
      'Dez',
    ];
    return '${months[date.month]} ${date.year}';
  }

  bool _isDateBlocked(DateTime date) {
    return widget.blockedDates.any(
      (d) => d.year == date.year && d.month == date.month && d.day == date.day,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 10, bottom: 2),
              child: IconButton(
                icon: const Icon(
                  Icons.chevron_left,
                  color: AppColor.pantone348C,
                  size: 35,
                ),
                onPressed: () {
                  _calendarController.backward!();
                },
              ),
            ),
            Text(
              'Calendário',
              style: TextStyle(
                color: AppColor.pantone7722C,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(right: 10, bottom: 2),
              child: IconButton(
                icon: const Icon(
                  Icons.chevron_right,
                  color: AppColor.pantone348C,
                  size: 35,
                ),
                onPressed: () {
                  _calendarController.forward!();
                },
              ),
            ),
          ],
        ),
        SfCalendar(
          controller: _calendarController,
          cellBorderColor: AppColor.pantone7722C.withAlpha(60),
          todayHighlightColor: AppColor.pantone348C,
          todayTextStyle: const TextStyle(
            color: AppColor.pantone7722C,
            fontWeight: FontWeight.w800,
          ),
          weekNumberStyle: WeekNumberStyle(
            textStyle: TextStyle(color: AppColor.danger),
          ),
          view: CalendarView.month,
          viewNavigationMode: ViewNavigationMode.none,
          selectionDecoration: BoxDecoration(
            color: Colors.transparent,
            border: Border.all(color: AppColor.pantone382C, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          headerStyle: CalendarHeaderStyle(
            textStyle: TextStyle(
              color: AppColor.pantone7722C,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          monthViewSettings: const MonthViewSettings(
            showAgenda: false,
            dayFormat: 'EEE',
          ),
          monthCellBuilder: (context, details) {
            bool isBlocked = _isDateBlocked(details.date);
            bool isSelected =
                _selectedDay != null &&
                _selectedDay!.year == details.date.year &&
                _selectedDay!.month == details.date.month &&
                _selectedDay!.day == details.date.day;

            return Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColor.pantone382C.withAlpha(100)
                    : isBlocked
                    ? AppColor.pantone348C.withAlpha(50)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${details.date.day}'.toUpperCase(),
                style: TextStyle(
                  color: isBlocked
                      ? AppColor.pantone348C
                      : AppColor.pantone7722C,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },

          onViewChanged: (ViewChangedDetails details) {
            final visibleDates = details.visibleDates;

            if (visibleDates.isNotEmpty) {
              final firstDate = visibleDates.first;

              final currentMonth = firstDate.month;
              final currentYear = firstDate.year;

              widget.onChangeMonth(currentMonth - 1);
              widget.onChangeYear(currentYear);
            }
          },
          onTap: (details) {
            if (details.date == null) return;

            final selectedDate = details.date!;
            bool isBlocked = _isDateBlocked(selectedDate);

            setState(() => _selectedDay = selectedDate);

            if (widget.showHour && !isBlocked) {
              _openTimePicker(selectedDate);
            } else {
              widget.onConfirm(selectedDate, null, isBlocked);
            }
          },
        ),
      ],
    );
  }
}
