import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/progress_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/toolbars/toolbar_app.component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_loader_flutter/image_loader_flutter.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../routers/app_routers.dart';
import '../../../../utils/extensions/convert.extencion.dart';

class ToolbarDetailChallengeComponent extends StatefulWidget {
  String title;
  String urlImage;

  ToolbarDetailChallengeComponent({
    super.key,
    required this.title,
    required this.urlImage,
  });

  @override
  State<ToolbarDetailChallengeComponent> createState() =>
      _ToolbarRewardsComponentState();
}

class _ToolbarRewardsComponentState
    extends State<ToolbarDetailChallengeComponent>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _cardHeight;
  late Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _cardHeight = Tween<double>(
      begin: 230,
      end: 280,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.9), // começa mais para baixo
      end: Offset.zero, // posição normal
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // inicia animação com um pequeno atraso
    Future.delayed(const Duration(milliseconds: 300), () {
      _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Stack(
          children: [
            Container(height: 330, color: Colors.white), // altura total da área
            Stack(
              children: [
                FutureBuilder(
                  future: ConvertData.base64ToFile(
                    widget.urlImage.toString(),
                    '${widget.title}.png',
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Padding(
                        padding: EdgeInsetsGeometry.only(top: 100),
                        child: ProgressAppComponent(),
                      );
                    }

                    if (snapshot.hasError || snapshot.data == null) {
                      return ClipRRect(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(24),
                          bottomRight: Radius.circular(24),
                        ),
                        child: ImageLoaderFlutterWidgets(
                          onTap: false,
                          width: double.infinity,
                          height: 265,
                          circle: false,
                          radius: 0,
                          image: widget.urlImage.toString(),
                          fit: BoxFit.cover,
                          bgColor: AppColor.neutral2,
                        ),
                      );
                    }

                    final file = snapshot.data!;

                    return ClipRRect(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(24),
                        bottomRight: Radius.circular(24),
                      ),
                      child: ImageLoaderFlutterWidgets(
                        onTap: false,
                        width: double.infinity,
                        height: 265,
                        circle: false,
                        radius: 0,
                        image: file.path,
                        fit: BoxFit.cover,
                        bgColor: AppColor.neutral2,
                      ),
                    );
                  },
                ),
              ],
            ),
            Positioned(
              top: 0,
              right: 0,
              left: 0,
              child: Container(
                width: double.infinity,
                height: 150,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black, Colors.transparent],
                    stops: [0.0, 0.9],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: ToolbarAppComponent(
                  onPressedMenu: () {},
                  title: 'Detalhes',
                  colorText: Colors.white,
                  colorIcon: Colors.white,
                ),
              ),
            ),
            Positioned(
              top: 200,
              right: 0,
              left: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () {},
                    child: Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(16)),
                      ),
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: AppColor.pantone348C,
                              borderRadius: BorderRadius.all(
                                Radius.circular(24),
                              ),
                            ),
                            child: SvgPicture.asset(
                              'assets/svg/background_card_checkin_rewards.svg',
                            ),
                          ),
                          Positioned(
                            right: 0,
                            left: 0,
                            top: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  TextComponent(
                                    textAlign: TextAlign.center,
                                    value: widget.title,
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontFamily: AppFont.UnimedSlab,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  showMenu(BuildContext context) {
    Get.toNamed(RoutesApp.MENU);
  }
}
