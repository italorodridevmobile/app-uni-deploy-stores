import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../utils/components/text_app.component.dart';

class CheckMotionComponent extends StatefulWidget {
  Function onCheck;

  CheckMotionComponent({super.key, required this.onCheck});

  @override
  State<CheckMotionComponent> createState() => _CheckMotionCardState();
}

class _CheckMotionCardState extends State<CheckMotionComponent> {
  int selectedMood = -1;

  final List<Map<String, dynamic>> moods = [
    {"emoji": "muito_mal.svg", "label": "Muito mal"},
    {"emoji": "mal.svg", "label": "Mal"},
    {"emoji": "neutro.svg", "label": "Neutro"},
    {"emoji": "bem.svg", "label": "Bem"},
    {"emoji": "muito_bem.svg", "label": "Muito bem"},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        color: AppColor.pantone7722C,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(moods.length, (index) {
                final mood = moods[index];
                final isSelected = selectedMood == index;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedMood = index;
                      widget.onCheck(index);
                    });
                  },
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: isSelected
                                ? Colors.transparent
                                : Colors.transparent,
                            child: SvgPicture.asset(
                              'assets/svg/${mood["emoji"]}',
                              width: isSelected ? 35 : 28,
                              height: isSelected ? 35 : 28,
                            ),
                          ),
                          if (isSelected)
                            Positioned(
                              top: -4,
                              right: -4,
                              child: SvgPicture.asset(
                                'assets/svg/check_verde.svg',
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      TextAppComponent(
                        value: mood["label"],
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
