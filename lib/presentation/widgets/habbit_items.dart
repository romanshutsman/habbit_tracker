import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:habbit_tracker/core/core.dart';
import 'package:habbit_tracker/domain/models/model.dart';
import 'package:habbit_tracker/presentation/widgets/add_edit_habbit.dart';
import 'package:habbit_tracker/presentation/widgets/habbit_item.dart';
import 'package:habbit_tracker/services/habbit_service.dart';
import 'package:habbit_tracker/services/hive_service.dart';

class HabbitItems extends StatefulWidget {
  const HabbitItems({super.key, this.currentFilter});
  final String? currentFilter;

  @override
  State<HabbitItems> createState() => _HabbitItemsState();
}

class _HabbitItemsState extends State<HabbitItems> {
  final _habbitService = HabbitService();

  Future<void> _handleHabbitChanged(Habbit habbit) async {
    await _habbitService.completeHabbit(habbit);
    showCompletionMessage(habbit);
  }

  void onViewHabbit(Habbit? habbit) {
    if (habbit != null) {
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
          child: AddEditHabbit(habbit: habbit, saveHabbit: editHabbit),
        ),
      );
    }
  }

  Future<void> editHabbit(Habbit habbit) async {
    await _habbitService.editHabbit(habbit);
    if (!mounted) return;
    showSnackBar(context, 'Successfully edited!');
  }

  Future<bool> _confirmDismiss(
    Habbit habbit,
    DismissDirection direction,
  ) async {
    final isDelete = direction == DismissDirection.endToStart;
    final title = isDelete ? 'Delete habit?' : 'Mark as completed?';
    final message = isDelete
        ? 'Are you sure you want to delete "${habbit.name}"?'
        : 'Are you sure you want to mark "${habbit.name}" as completed?';

    if (!isDelete && habbit.isCompleted) {
      return false;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(isDelete ? 'Delete' : 'Complete'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return false;
    }

    // Complete: update Hive but keep the row (do not dismiss the widget).
    if (!isDelete) {
      await _habbitService.completeHabbit(habbit);
      showCompletionMessage(habbit);
      return false;
    }

    return true;
  }

  void showCompletionMessage(Habbit oldHabbit) {
    if (oldHabbit.isCompleted == false) {
      showSnackBar(context, 'Successfully completed!');
    }
  }

  void _onDismissed(Habbit habbit, DismissDirection direction) {
    if (direction == DismissDirection.endToStart) {
      _habbitService.deleteHabbit(habbit);
      showSnackBar(context, 'Successfully deleted!');
    }
  }

  List<Habbit> getFilteredItems(List<Habbit> habbits) {
    final currentFilter = widget.currentFilter;
    return habbits.where((h) {
      if (currentFilter == 'Completed') return h.isCompleted == true;
      if (currentFilter == 'Active') return h.isCompleted == false;

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<dynamic>>(
      valueListenable: _habbitService.habitsListenable(),
      builder: (context, box, _) {
        final items = getFilteredItems(_habbitService.getHabbitsSync());

        if (items.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No habits yet. Tap Add.')),
          );
        }

        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final habbit = items[index];
            return HabbitItem(
              habbit: habbit,
              onChanged: _handleHabbitChanged,
              onDoubleTap: onViewHabbit,
              confirmDismiss: _confirmDismiss,
              onDismissed: _onDismissed,
            );
          },
        );
      },
    );
  }
}
