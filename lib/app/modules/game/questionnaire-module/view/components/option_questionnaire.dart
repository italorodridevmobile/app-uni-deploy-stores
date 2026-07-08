import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:flutter/material.dart';

class OptionQuestionnaire extends StatelessWidget {
  const OptionQuestionnaire({
    super.key,
    required this.text,
    required this.isSelected,
    required this.value,
    required this.onPress,
  });

  final int value;
  final bool isSelected;
  final String text;
  final Function onPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onPress();
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: isSelected ? 350 : 0),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        width: double.infinity,
        decoration: BoxDecoration(
          color: isSelected ? AppColor.success[100] : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: BoxBorder.all(
            color: isSelected ? AppColor.success[100]! : AppColor.highlight9,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: AppColor.pantone7722C,
            fontWeight: FontWeight.w600,
            fontSize: 14,
            fontFamily: AppFont.UnimedSans,
          ),
        ),
      ),
    );
  }
}
