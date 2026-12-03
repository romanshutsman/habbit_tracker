import 'package:flutter/material.dart';
import 'package:habbit_tracker/core/core.dart';
import 'package:habbit_tracker/domain/models/model.dart';

class HabbitItem extends StatelessWidget {
  const HabbitItem({
    super.key,
    required this.habbit,
    required this.onChanged,
    required this.onDoubleTap,
    required this.confirmDismiss,
    required this.onDismissed,
  });

  final Habbit habbit;
  final void Function(Habbit) onChanged;
  final void Function(Habbit?) onDoubleTap;
  final Future<bool> Function(Habbit habbit, DismissDirection direction)
      confirmDismiss;
  final void Function(Habbit habbit, DismissDirection direction) onDismissed;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Dismissible(
        key: ValueKey(habbit.id),
        direction: DismissDirection.horizontal,
        confirmDismiss: (direction) => confirmDismiss(habbit, direction),
        onDismissed: (direction) => onDismissed(habbit, direction),
        background: Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 24),
          decoration: const BoxDecoration(
            color: Colors.green,
            borderRadius: radius,
          ),
          child: const Icon(Icons.check, color: Colors.white),
        ),
        secondaryBackground: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: const BoxDecoration(
            color: Colors.red,
            borderRadius: radius,
          ),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        child: InkWell(
          onDoubleTap: () => onDoubleTap(habbit),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Color(habbit.color)
                            .withValues(alpha: habbit.isCompleted ? 0.5 : 1.0),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habbit.name,
                          style: TextStyle(
                            fontSize: 18,
                            color: habbit.isCompleted
                                ? Colors.grey
                                : Colors.black,
                            fontWeight: FontWeight.bold,
                            decoration: habbit.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        Text(
                          habbit.description,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      TimeFormatter.formatTime(habbit.remindAt),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: habbit.isCompleted
                            ? Colors.grey
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  Checkbox(
                    key: ValueKey('${habbit.id}-${habbit.isCompleted}'),
                    value: habbit.isCompleted,
                    onChanged: habbit.isCompleted
                        ? null
                        : (_) => onChanged(habbit),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}