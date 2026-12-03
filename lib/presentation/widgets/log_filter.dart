import 'dart:math';

import 'package:flutter/material.dart';
import 'package:habbit_tracker/services/log_service.dart';

class LogFilter extends StatefulWidget {
  const LogFilter({super.key, required this.filterChanged});

  final void Function(String) filterChanged;

  @override
  State<LogFilter> createState() => _LogFilterState();
}

class _LogFilterState extends State<LogFilter> {
  static const _labels = LogService.logDateFilters;

  final List<bool> _selectedButton = <bool>[true, false, false, false];

  @override
  Widget build(BuildContext context) {
    final width =
        MediaQuery.of(context).size.width * 0.9 / max(1, _labels.length);
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Container(
        alignment: Alignment.center,
        child: ToggleButtons(
          direction: Axis.horizontal,
          onPressed: (int index) {
            setState(() {
              for (int i = 0; i < _selectedButton.length; i++) {
                _selectedButton[i] = i == index;
              }
              widget.filterChanged(_labels[index]);
            });
          },
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          constraints: BoxConstraints(
            maxWidth: width,
            minWidth: width,
            minHeight: 40,
            maxHeight: 40,
          ),
          isSelected: _selectedButton,
          children: _labels.map((l) => Text(l)).toList(),
        ),
      ),
      ),
    );
  }
}