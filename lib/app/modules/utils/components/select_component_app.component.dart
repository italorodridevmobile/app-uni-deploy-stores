import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:flutter/material.dart';

class SelectAppComponent extends StatefulWidget {
  final Function(dynamic)? onChanged;
  final bool enabled;
  final bool enabledBorder;
  final bool centerSelectedValue;
  final List<MenuItemData> menuItemData;
  final Color primaryColor;
  final String? labelText;
  final dynamic initialValue;
  final double? width;

  const SelectAppComponent({
    super.key,
    this.onChanged,
    this.enabled = true,
    this.enabledBorder = true,
    this.centerSelectedValue = false,
    this.menuItemData = const [],
    required this.primaryColor,
    this.labelText,
    this.width,
    this.initialValue,
  });

  @override
  State<SelectAppComponent> createState() =>
      _SelectAppComponentState();
}

class _SelectAppComponentState
    extends State<SelectAppComponent> {
  dynamic value;

  late FocusNode focusNode;

  bool hasFocus = false;

  @override
  void initState() {
    super.initState();

    focusNode = FocusNode();

    focusNode.addListener(() {
      if (mounted) {
        setState(() {
          hasFocus = focusNode.hasFocus;
        });
      }
    });

    if (widget.initialValue != null) {
      value = widget.initialValue;
    } else if (widget.menuItemData.isNotEmpty) {
      value = widget.menuItemData.first.value;
    }
  }

  @override
  void dispose() {
    focusNode.dispose();
    super.dispose();
  }

  void setValue(dynamic val) {
    setState(() {
      value = val;
    });
  }

  Widget buildItem({
    required String label,
    bool isSelected = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
            textAlign: widget.centerSelectedValue
                ? TextAlign.center
                : TextAlign.start,
            style: TextStyle(
              color: isSelected
                  ? AppColor.pantone382C
                  : AppColor.pantone348C,
              fontFamily: AppFont.UnimedSlab,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),

        if (isSelected) ...[
          const SizedBox(width: 8),
          const Icon(
            Icons.check,
            size: 18,
            color: AppColor.pantone382C,
          ),
        ],
      ],
    );
  }

  List<DropdownMenuItem<dynamic>> buildMenuItems() {
    return widget.menuItemData.map((data) {
      final isSelected = value == data.value;

      return DropdownMenuItem<dynamic>(
        value: data.value,
        enabled: widget.enabled,
        child: buildItem(
          label: data.label,
          isSelected: isSelected,
        ),
      );
    }).toList();
  }

  List<Widget> buildSelectedItems(BuildContext context) {
    return widget.menuItemData.map((data) {
      return Align(
        alignment: widget.centerSelectedValue
            ? Alignment.center
            : Alignment.centerLeft,
        child: Text(
          data.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          softWrap: false,
          style: const TextStyle(
            color: AppColor.pantone348C,
            fontFamily: AppFont.UnimedSlab,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width ?? double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.labelText != null) ...[
            Text(
              widget.labelText!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColor.pantone348C,
                fontFamily: AppFont.UnimedSans,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 8),
          ],

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
            ),
            decoration: BoxDecoration(
              border: widget.enabledBorder
                  ? Border.all(
                      width: 1.2,
                      color: hasFocus
                          ? widget.primaryColor
                          : AppColor.neutral2,
                    )
                  : null,

              borderRadius: BorderRadius.circular(12),

              color: widget.enabled
                  ? Colors.white
                  : Colors.grey.shade100,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<dynamic>(
                value: value,
                focusNode: focusNode,
                isExpanded: true,
                borderRadius: BorderRadius.circular(12),
                menuMaxHeight: 320,
                itemHeight: 52,
                dropdownColor: Colors.white,
                icon: Icon(
                  hasFocus
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColor.pantone382C,
                ),
                selectedItemBuilder: buildSelectedItems,
                items: buildMenuItems(),
                onChanged: widget.enabled
                    ? (dynamic val) {
                        setValue(val);
                        if (widget.onChanged != null) {
                          widget.onChanged!(val);
                        }
                      }
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MenuItemData {
  final String label;
  final dynamic value;

  const MenuItemData({
    required this.label,
    required this.value,
  });
}