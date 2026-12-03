import 'package:flutter/material.dart';
import 'package:habbit_tracker/presentation/widgets/current_status.dart';
import 'package:habbit_tracker/presentation/widgets/filter.dart';
import 'package:habbit_tracker/presentation/widgets/habbit_items.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? currentFilter;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        CurrentStatus(),
        const SizedBox(height: 16),
        Filter(filterChanged: (f) => setState(() => currentFilter = f)),
        Expanded(child: HabbitItems(currentFilter: currentFilter)),
      ],
    );
  }
}
