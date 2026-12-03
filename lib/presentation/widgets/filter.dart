import 'dart:math';

import 'package:flutter/material.dart';

class Filter extends StatefulWidget {
  const Filter({super.key, required this.filterChanged});

  final void Function(String) filterChanged;

  @override
  State<Filter> createState() => _FilterState();
}

class _FilterState extends State<Filter> {
  static const _labels = ['All', 'Active', 'Completed'];

  final List<bool> _selectedButton = <bool>[true, false, false];
  @override
  Widget build(BuildContext context) {
    final width =
        MediaQuery.of(context).size.width * 0.9 / max(1, _labels.length);
    return SizedBox(
      width: double.infinity,

      child: Container(
        alignment: Alignment.center,
        child: ToggleButtons(
          direction: Axis.horizontal,
          onPressed: (int index) {
            setState(() {
              // The button that is tapped is set to true, and the others to false.
              for (int i = 0; i < _selectedButton.length; i++) {
                _selectedButton[i] = i == index;
              }
              widget.filterChanged(_labels[index]);
            });
          },
          borderRadius: const .all(Radius.circular(8)),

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
    );
  }
}
