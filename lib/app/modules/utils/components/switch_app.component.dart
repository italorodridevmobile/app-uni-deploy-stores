import 'package:flutter/material.dart';

class SwitchAppComponent extends StatefulWidget {
  const SwitchAppComponent({
    this.initialValue = false,
    this.onChanged,
    this.color = Colors.blue,
    this.checkedIconData,
    this.uncheckedIconData,
    Key? key,
  }) : super(key: key);
  final bool initialValue;
  final Color color;
  final IconData? checkedIconData;
  final IconData? uncheckedIconData;
  final void Function(bool)? onChanged;

  @override
  State<SwitchAppComponent> createState() => _SwitchComponentState();
}

class _SwitchComponentState extends State<SwitchAppComponent> {
  late bool checked;

  @override
  void initState() {
    checked = widget.initialValue;
    super.initState();
  }

  @override
  void didUpdateWidget(covariant SwitchAppComponent oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialValue != widget.initialValue) {
      setState(() {
        checked = widget.initialValue;
      });
    }
  }

  setChecked(bool val) {
    setState(() {
      checked = val;
    });
    if (widget.onChanged != null) widget.onChanged!(val);
  }

  @override
  Widget build(BuildContext context) {
    const double trackWidth = 51;
    const double trackHeight = 31;
    return GestureDetector(
      onTap: () {
        setChecked(!checked);
      },
      child: Container(
        width: trackWidth,
        height: trackHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          color: checked ? widget.color : widget.color.withAlpha(150),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 150),
          curve: Curves.decelerate,
          alignment: checked ? Alignment.centerRight : Alignment.centerLeft,
          child: FittedBox(
            child: Container(
              width: trackWidth,
              height: trackWidth,
              margin: const EdgeInsets.all(2),
              child: Material(
                elevation: 2,
                type: MaterialType.circle,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: FittedBox(
                    child: Icon(
                      checked
                          ? widget.checkedIconData
                          : widget.uncheckedIconData,
                      color: checked
                          ? widget.color
                          : widget.color.withAlpha(60),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
