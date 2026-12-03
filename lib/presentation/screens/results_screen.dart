import 'package:flutter/material.dart';
import 'package:habbit_tracker/presentation/widgets/results_items.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 8),
        Expanded(child: ResultsItems()),
      ],
    );
  }
}