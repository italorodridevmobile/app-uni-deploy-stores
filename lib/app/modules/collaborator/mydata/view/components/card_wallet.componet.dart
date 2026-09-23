import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../data/models/collaborator/profile.model.dart';
import '../../../../utils/components/switch_app.component.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../../../utils/extensions/date_time_extensions.dart';
import '../../../../utils/extensions/string_extensions.dart';
import '../../controller/mydata.controller.dart';

class CardWalletComponent extends StatefulWidget {
  ProfileModel data;
  CardWalletComponent({super.key, required this.data});

  @override
  State<CardWalletComponent> createState() => _CardWalletComponentState();
}

class _CardWalletComponentState extends State<CardWalletComponent>
    with SingleTickerProviderStateMixin {
  MyDataController controller = Get.put(MyDataController());
  ValueNotifier<bool> isFront = ValueNotifier(true);
  ValueNotifier<bool> isOpenModal = ValueNotifier(false);
  late AnimationController animController;
  late Animation<double> animation;
  double sizeCard = 570;
  double fontSizeTitle = 14;
  double fontSizeSubtitle = 12;
  double offsetDyInfoModal = -190;
  Color primaryGreen = Color(0xFF0B8F4F);
  Color lightGreen = Color.fromARGB(255, 255, 255, 255);
  Color lightGrey = Color.fromARGB(255, 112, 112, 112);
  final LayerLink _layerLink = LayerLink();

  @override
  void initState() {
    super.initState();
    if (widget.data.nomeUsuario == '') {
      sizeCard = 540;
    } else {
      sizeCard = 570;
    }

    resetData();
    animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    animation = Tween<double>(begin: 0, end: pi).animate(animController);
  }

  @override
  void dispose() {
    resetData();
    super.dispose();
  }

  resetData() {
    isFront.value = true;
    isOpenModal.value = false;
    closeModals();
  }

  closeModals() {
    controller.closeModals();

    if (isFront.value == true) {
      offsetDyInfoModal = -122;
    } else {
      offsetDyInfoModal = -170;
    }
    isOpenModal.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return _buildCardView(context);
  }

  void toggleCard() {
    if (isFront.value) {
      animController.forward();
    } else {
      animController.reverse();
    }

    isFront.value = !isFront.value;
    closeModals();
  }

  Widget _buildCardView(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            ValueListenableBuilder(
              valueListenable: isFront,
              builder: (context, bool frontValue, child) {
                return AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) {
                    final isFrontVisible = animation.value <= pi / 2;

                    return GestureDetector(
                      onHorizontalDragEnd: (details) {
                        toggleCard();
                      },
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(animation.value),
                        child: isFrontVisible
                            ? _buildFrontCard()
                            : Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.rotationY(pi),
                                child: _buildBackCard(),
                              ),
                      ),
                    );
                  },
                );
              },
            ),
            Positioned(
              bottom: -18,
              left: 0,
              right: 0,
              child: Center(child: buttonMoreInfo()),
            ),
          ],
        ),

        const SizedBox(height: 45),
        _buildToggle(),
        SizedBox(height: 20),
      ],
    );
  }

  Widget headerCard({
    required String logo,
    required Color borderColor,
    required Color textColor,
    required Color backgroundColor,
  }) {
    String? photoBase64 = widget.data.photo;

    Uint8List? iconBytes;

    if (photoBase64 != null) {
      iconBytes = base64Decode(photoBase64);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 10, right: 10, top: 35, bottom: 35),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border.all(color: borderColor),
        gradient: LinearGradient(
          colors: [AppColor.pantone348C, AppColor.pantone7722C],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: SvgPicture.asset(
                  'assets/images/element_wallet.svg',
                  width: 50,
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: SvgPicture.asset('assets/images/$logo', width: 160),
                ),
              ),
            ],
          ),
          SizedBox(height: 32),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.transparent,
            ),
            height: 200,
            width: 120,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: iconBytes != null
                  ? Image.memory(iconBytes, fit: BoxFit.cover)
                  : Image.asset('assets/images/avatar.png', fit: BoxFit.cover),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrontCard() {
    return Container(
      height: sizeCard,
      margin: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: lightGreen,
        border: Border.all(color: AppColor.pantone7722C),
      ),
      child: Column(
        children: [
          headerCard(
            logo: 'logo_unimedjp.svg',
            borderColor: primaryGreen,
            textColor: Colors.white,
            backgroundColor: primaryGreen,
          ),

          Container(color: Colors.white, height: 5),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                TextAppComponent(
                  textAlign: TextAlign.center,
                  value: formatterName(widget.data.nomeCompleto.toString()),
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: AppColor.pantone348C,
                ),
                SizedBox(height: 10),
                Center(
                  child: TextAppComponent(
                    textAlign: TextAlign.center,
                    value: formatterName(widget.data.setorNome.toString()),
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: AppColor.pantone348C,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackCard() {
    return Container(
      height: sizeCard,
      margin: EdgeInsets.all(16),
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.pantone7722C),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextAppComponent(
            value:
                'Nome: ${formatterName(widget.data.nomeCompleto.toString())}',
            fontWeight: FontWeight.w600,
            fontSize: fontSizeSubtitle,
            height: 2,
          ),
          SizedBox(height: 8),
          TextAppComponent(
            value:
                'Matrícula: ${removePrimaryLetter(widget.data.matricula.toString())}',
            fontWeight: FontWeight.w600,
            fontSize: fontSizeSubtitle,
            height: 2,
          ),
          TextAppComponent(
            value: 'Cargo: ${widget.data.cargo.toString()}',
            fontWeight: FontWeight.w600,
            fontSize: fontSizeSubtitle,
          ),
          /* 
          Spacer(),
          TextAppComponent(
            value: "• Este cartão é de uso pessoal e instransferível.",
            fontWeight: FontWeight.w600,
            fontSize: fontSizeSubtitle,
            height: 2,
          ),
          TextAppComponent(
            value: "• Uso obrigatório nas dependências da Cooperativa.",
            fontWeight: FontWeight.w600,
            fontSize: fontSizeSubtitle,
            height: 2,
          ),
          TextAppComponent(
            value:
                "• Em caso de perda ou extravio, comunicar imediata-\nmente o Departamento de Gestão de Pessoas.",
            fontWeight: FontWeight.w600,
            fontSize: fontSizeSubtitle,
          ),
          */
          SizedBox(height: 40),
          const Spacer(),
          TextAppComponent(
            value: 'Unimed João Pessoa',
            textAlign: TextAlign.center,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          TextAppComponent(
            value: 'www.unimedjp.com.br',
            textAlign: TextAlign.left,
            fontWeight: FontWeight.w600,
            fontSize: fontSizeSubtitle,
          ),
          TextAppComponent(
            value:
                'Rua Marechal Deodoro da Fonseca, 420 - Torre\nCEP 58.040-910 - João Pessoa - PB',
            textAlign: TextAlign.left,
            fontWeight: FontWeight.w600,
            fontSize: fontSizeSubtitle,
          ),
          SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget buttonMoreInfo() {
    Size size = MediaQuery.of(context).size;

    return SizedBox(
      width: size.width,
      child: ValueListenableBuilder<bool>(
        valueListenable: isOpenModal,
        builder: (context, bool modalOpened, child) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextAppComponent(
                value: modalOpened == false
                    ? 'Mais informações'
                    : 'Fechar informações',
                fontWeight: FontWeight.w600,
                color: AppColor.pantone7722C,
              ),
              const SizedBox(width: 5),
              CompositedTransformTarget(
                link: _layerLink,
                child: InkWell(
                  borderRadius: const BorderRadius.all(Radius.circular(100)),
                  onTap: () async {
                    isOpenModal.value = !isOpenModal.value;

                    if (modalOpened == true) {
                      closeModals();
                    } else if (modalOpened == false) {
                      await showMoreInfoModal(context, isFront.value);
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColor.pantone382C,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColor.pantone7722C,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      modalOpened == false ? Icons.add : Icons.close,
                      color: AppColor.pantone7722C,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextAppComponent(
          value: "Frente",
          color: AppColor.pantone7722C,
          fontWeight: FontWeight.w600,
        ),
        SizedBox(width: 8),
        ValueListenableBuilder(
          valueListenable: isFront,
          builder: (context, bool isFrontValue, child) {
            return SwitchAppComponent(
              initialValue: !isFrontValue,
              onChanged: (value) {
                toggleCard();
              },
              color: AppColor.pantone382C,
            );
          },
        ),
        SizedBox(width: 8),
        TextAppComponent(
          value: "Verso",
          color: AppColor.pantone7722C,
          fontWeight: FontWeight.w600,
        ),
      ],
    );
  }

  Widget buildContentInfoModalFront() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _infoItem(
                  widget.data.telefone != null
                      ? StringExtensions.formatePhone(
                          widget.data.telefone.toString(),
                        )
                      : 'N/D',
                  "Telefone",
                  CrossAxisAlignment.start,
                  TextAlign.left,
                ),
                _infoItem(
                  formateDateBR(widget.data.data.toString()),
                  "Admissão",
                  CrossAxisAlignment.end,
                  TextAlign.right,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  String formateDateBR(String data) {
    final date = DateTime.parse(data);
    return DateFormat('dd/MM/yyyy').format(date);
  }

  Widget buildContentInfoModalBack() {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: _infoItem(
            removePrimaryLetter(widget.data.matricula.toString()),
            "Matrícula",
            CrossAxisAlignment.start,
            TextAlign.left,
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: _infoItem(
            '${widget.data.cidade.toString()} - ${widget.data.estado.toString()}',
            "Cidade / Estado",
            CrossAxisAlignment.start,
            TextAlign.left,
          ),
        ),
      ],
    );
  }

  showMoreInfoModal(BuildContext context, bool isFrontCardInfo) async {
    late OverlayState overlayStateFront = Overlay.of(context);

    controller.overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            top: 0,
            bottom: 0,
            right: 0,
            left: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                closeModals();
              },
              child: Container(color: Colors.black.withAlpha(60)),
            ),
          ),

          Positioned(
            left: 10,
            child: Material(
              color: Colors.transparent,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: Offset(
                  -180,
                  offsetDyInfoModal,
                ), // ajusta posição do tooltip
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    Container(
                      width: 320,
                      height: isFront.value ? 100 : 148,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F6A5A),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ValueListenableBuilder(
                            valueListenable: isFront,
                            builder: (context, bool isFront, child) {
                              if (isFront == true) {
                                return buildContentInfoModalFront();
                              } else {
                                return buildContentInfoModalBack();
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    Positioned(
                      bottom: -20,
                      right: 90,
                      child: Align(
                        alignment: const FractionalOffset(0.20, 0),
                        child: CustomPaint(
                          size: const Size(45, 35),
                          painter: TrianglePainter(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    overlayStateFront.insert(controller.overlayEntry!);
  }

  Widget _infoItem(
    String value,
    String label,
    CrossAxisAlignment? crossAxisAlignment,
    TextAlign textAlign,
  ) {
    return Column(
      crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.start,
      children: [
        TextAppComponent(
          value: value,
          color: Colors.white,
          fontWeight: FontWeight.bold,
          textAlign: textAlign,
        ),
        TextAppComponent(
          value: label,
          color: Colors.white70,
          fontSize: 12,
          textAlign: textAlign,
        ),
      ],
    );
  }

  String formatterName(String name) {
    return name
        .toLowerCase()
        .split(' ')
        .where((p) => p.isNotEmpty)
        .map((el) => el[0].toUpperCase() + el.substring(1))
        .join(' ');
  }

  String removePrimaryLetter(String text) {
    if (text.isEmpty) return text;
    return text.substring(1);
  }
}

class TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Color(0xFF0F6A5A);

    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width / 2, size.height);
    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
