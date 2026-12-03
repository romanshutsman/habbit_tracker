import 'package:flutter/material.dart';
import 'package:habbit_tracker/presentation/widgets/progress_ring.dart';
import 'package:habbit_tracker/services/services.dart';
import 'package:hive/hive.dart';

class CurrentStatus extends StatelessWidget {
  CurrentStatus({super.key});

  final _habbitService = HabbitService();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onContainer = theme.colorScheme.onPrimaryContainer;

    return ValueListenableBuilder<Box<dynamic>>(
      valueListenable: _habbitService.habitsListenable(),
      builder: (context, box, _) {
        final items = _habbitService.getHabbitsSync();
        final doneCount = items.where((h) => h.isCompleted).length;
        final total = items.length;
        final progress = total == 0 ? 0.0 : doneCount / total;
        final percent = (progress * 100).round();
        final ringProgress = total == 0 ? 0.0 : progress.clamp(0.0, 1.0);

        return Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
          child: Card(
            elevation: 0,
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.55),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Completed Today',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: onContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          total == 0
                              ? 'Add a habit to track your progress'
                              : '$doneCount of $total habits done',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: onContainer.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  ProgressRing(
                    progress: ringProgress,
                    color: theme.colorScheme.primary,
                    size: 76,
                    strokeWidth: 7,
                    child: Text(
                      total == 0 ? '—' : '$percent%',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: onContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
