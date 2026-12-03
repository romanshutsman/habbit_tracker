import 'package:flutter/material.dart';
import 'package:habbit_tracker/core/utils/utils.dart';
import 'package:habbit_tracker/presentation/screens/screens.dart';
import 'package:habbit_tracker/presentation/widgets/widgets.dart';

import '../../domain/models/model.dart';
import '../../services/services.dart';

class ShellApp extends StatefulWidget {
  const ShellApp({super.key, required this.title});
  final String title;

  @override
  State<ShellApp> createState() => _ShellAppState();
}

class _ShellAppState extends State<ShellApp> {
  final _habbitService = HabbitService();
  int _currentIndex = 0;

  void changeIndex(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void openCreationPoup() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: AddEditHabbit(saveHabbit: addNewHabbit),
      ),
    );
  }

  Future<void> addNewHabbit(Habbit habbit) async {
    await _habbitService.createHabbit(habbit);
    if (!mounted) return;
    showSnackBar(context, 'Added');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [HomeScreen(), HistoryScreen(), ResultsScreen()],
      ),
      bottomNavigationBar: AppNavigationBar(onIndexChanged: changeIndex),
      floatingActionButton: FloatingActionButton.large(
        onPressed: openCreationPoup,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.add, size: 25),
            Text('Add', style: TextStyle(fontSize: 20)),
          ],
        ),

        // icon: const Icon(Icons.add, size: 30),
      ),
    );
  }
}
