import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/collaborator/media.model.dart';
import '../../../../../services/config.service.dart';
import '../../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../../utils/components/calendar_app.component.dart';
import '../../../../utils/components/progress_app.component.dart';
import '../../../../utils/components/select_component_app.component.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../../../utils/components/toolbars/toolbar_app.component.dart';
import '../../../../utils/extensions/date_time_extensions.dart';
import '../../detail-event/view/detail_event.dart';
import '../controller/calendar_events.controller.dart';
import '../enums/events_calendar.enum.dart';
import 'components/card_event_calendar.dart';

class CalendarEventsPage extends GetView<CalendarEventsController> {
  final ConfigService configService = Get.find<ConfigService>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return LoadingOverlay(
        isLoading: configService.isLoading,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          appBar: AppBar(
            bottom: PreferredSize(
              preferredSize: const Size(double.infinity, 0),
              child: ToolbarAppComponent(
                onPressedMenu: () {},
                title: "Calendário de Eventos",
                showMenu: false,
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Padding(
                    padding: EdgeInsets.all(10),
                    child: Column(
                      children: [
                        TextAppComponent(
                          value: 'Calendário de Eventos',
                          color: AppColor.pantone348C,
                          fontSize: 24,
                          fontFamily: AppFont.UnimedSlab,
                          fontWeight: FontWeight.w300,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8),
                        TextAppComponent(
                          fontWeight: FontWeight.w400,
                          fontSize: 16,
                          textAlign: TextAlign.center,
                          fontFamily: AppFont.UnimedSans,
                          color: AppColor.pantone7722C,
                          value: 'Fique por dentro dos próximos eventos.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 350,
                    child: SelectAppComponent(
                      initialValue: EventsCalendarEnum.CALENDARIO_PAGAMENTO,
                      enabledBorder: true,
                      primaryColor: AppColor.pantone348C,
                      centerSelectedValue: false,
                      menuItemData: [
                        MenuItemData(
                          label: EventsCalendarEnum.CALENDARIO_PAGAMENTO,
                          value: EventsCalendarEnum.CALENDARIO_PAGAMENTO,
                        ),
                        MenuItemData(
                          label: EventsCalendarEnum.MENTAL_MED,
                          value: EventsCalendarEnum.MENTAL_MED,
                        ),

                        MenuItemData(
                          label: EventsCalendarEnum.PROJETOS,
                          value: EventsCalendarEnum.PROJETOS,
                        ),
                        MenuItemData(
                          label: EventsCalendarEnum.LABORAIS,
                          value: EventsCalendarEnum.LABORAIS,
                        ),
                        MenuItemData(
                          label: EventsCalendarEnum.COMUNICADOS,
                          value: EventsCalendarEnum.COMUNICADOS,
                        ),
                        MenuItemData(
                          label: EventsCalendarEnum.OUTROS,
                          value: EventsCalendarEnum.OUTROS,
                        ),
                      ],
                      onChanged: (category) {
                        controller.getCalendarEvents(category);
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  ValueListenableBuilder(
                    valueListenable: controller.listEvents,
                    builder: (context, List<MediaModel> list, child) {
                      return CalendarPickerAppComponent(
                        showHour: false,
                        blockedDates: list
                            .map((e) => parseDateSafe(e.time?.toString()))
                            .whereType<DateTime>()
                            .toList(),
                        unavailableHours: [],
                        onConfirm: (date, time, isBlocked) {
                          controller.selectedDate.value = date.toString();
                          controller.filterDate(date.toString());
                        },
                        onChangeMonth: (month) => {},
                        onChangeYear: (year) => {}
                      );
                    },
                  ),
                  const SizedBox(height: 8),

                  Padding(
                    padding: EdgeInsetsGeometry.all(10),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            TextAppComponent(
                              value: 'Eventos',
                              color: AppColor.pantone348C,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            ValueListenableBuilder(
                              valueListenable: controller.selectedDate,
                              builder: (context, dateSelected, child) {
                                return TextAppComponent(
                                  value: dateSelected.isNotEmpty
                                      ? 'Veja abaixo todos os eventos de ${DateTimeExtensions.formatDate(dateSelected, 'dd/MM/yyyy')}'
                                      : 'Selecione uma data para ver os eventos',
                                  color: AppColor.neutral1,
                                  fontSize: 14,
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Divider(color: AppColor.neutral2, height: 1),
                  const SizedBox(height: 8),
                  controller.isLoading.value
                      ? Padding(
                          padding: EdgeInsets.symmetric(vertical: 100),
                          child: ProgressAppComponent(),
                        )
                      : ValueListenableBuilder(
                          valueListenable: controller.listEventsFilter,
                          builder: (context, List<MediaModel> list, child) {
                            if (list.isNotEmpty) {
                              return SizedBox(
                                height: 265,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: list.length,
                                  itemBuilder: (context, index) {
                                    final data = list[index];
                                    return CardEventCalendar(
                                      data: data,
                                      onPressed: () {
                                        showDetailPostModal(context, data);
                                      },
                                    );
                                  },
                                ),
                              );
                            } else {
                              return Padding(
                                padding: EdgeInsets.only(top: 100),
                                child: InfoListClearAppComponent(
                                  message: "Nenhum evento agendado.",
                                ),
                              );
                            }
                          },
                        ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      );
    });
    ;
  }

  DateTime? parseDateSafe(String? date) {
    if (date == null || date.isEmpty) return null;

    try {
      return DateTime.parse(date);
    } catch (e) {
      return null;
    }
  }

  void showDetailPostModal(BuildContext context, MediaModel data) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailEventModal(data: data)),
    );
  }
}
