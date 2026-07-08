import 'package:app_colabora_unimedjp/app/modules/utils/components/coins_counter.component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../services/authentication.service.dart';
import '../../../auth/login/enums/user_created_type.enum.dart';
import '../../../collaborator/menu/view/menu_collaborator.dart';

class ToolbarAppComponent extends StatefulWidget {
  final String title;
  final Color? colorText;
  final Color? colorIcon;
  final Function? onPressedBack;
  final bool showBackButton;
  final Function onPressedMenu;
  final bool showShadow;
  final bool? showMenu;

  const ToolbarAppComponent({
    super.key,
    required this.onPressedMenu,
    required this.title,
    this.colorIcon,
    this.colorText,
    this.onPressedBack,
    this.showBackButton = true,
    this.showMenu,
    this.showShadow = true,
  });

  @override
  State<ToolbarAppComponent> createState() => _ToolbarAppComponentState();
}

class _ToolbarAppComponentState extends State<ToolbarAppComponent>
    with SingleTickerProviderStateMixin {
  final authService = Get.find<AuthenticationService>();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: authService.userSession,
      builder: (context, data, child) {
        if (data?.userType == UserCreatedTypeEnum.PJ) {
          return Container();
        } else {
          return SizedBox(
            height: 56,
            child: Column(
              children: [
                Flexible(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 100,
                        child: widget.showBackButton
                            ? IconButton(
                                iconSize: 20,
                                onPressed: () {
                                  if (widget.onPressedBack != null) {
                                    widget.onPressedBack!();
                                  } else {
                                    Get.back();
                                  }
                                },
                                icon: Icon(
                                  Icons.arrow_back_ios,
                                  color:
                                      widget.colorText ?? AppColor.pantone348C,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),

                      // Título realmente centralizado
                      Expanded(
                        child: Center(
                          child: TextComponent(
                            value: widget.title,
                            fontSize: 14,
                            color: widget.colorText ?? AppColor.pantone348C,
                          ),
                        ),
                      ),

                      SizedBox(
                        width: widget.showMenu == false ? 100 : 130,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            widget.showMenu == false
                                ? Container()
                                : CoinsCounterAppComponent(
                                    colorText: AppColor.pantone7722C,
                                    colorBackground: AppColor.pantone382C,
                                  ),
                            widget.showMenu == false
                                ? Container()
                                : Padding(
                                    padding: EdgeInsetsGeometry.only(right: 15),
                                    child: IconButton(
                                      onPressed: () {
                                        toScreenMenu(context);
                                      },
                                      icon: SvgPicture.asset(
                                        'assets/svg/menu.svg',
                                        width: 15,
                                        height: 15,
                                        colorFilter: ColorFilter.mode(
                                          widget.colorIcon ??
                                              AppColor.pantone348C,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  height: 1,
                  color: widget.showShadow
                      ? AppColor.neutral4
                      : Colors.transparent,
                ),
              ],
            ),
          );
        }
      },
    );
  }

  void toScreenMenu(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MenuCollaboratorPage()),
    );
  }
}
