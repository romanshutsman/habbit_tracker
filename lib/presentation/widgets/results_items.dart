import 'package:flutter/material.dart';
import 'package:habbit_tracker/presentation/widgets/progress_ring.dart';
import 'package:habbit_tracker/services/habbit_service.dart';
import 'package:habbit_tracker/services/log_service.dart';
import 'package:habbit_tracker/services/results_service.dart';
import 'package:hive/hive.dart';

class ResultsItems extends StatefulWidget {
  const ResultsItems({super.key});

  @override
  State<ResultsItems> createState() => _ResultsItemsState();
}

class _ResultsItemsState extends State<ResultsItems> {
  final _resultsService = ResultsService();
  final _habbitService = HabbitService();
  final _logService = LogService();

  static const _hPad = 20.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ValueListenableBuilder<Box<dynamic>>(
      valueListenable: _logService.logsListenable(),
      builder: (context, _, __) {
        return ValueListenableBuilder<Box<dynamic>>(
          valueListenable: _habbitService.habitsListenable(),
          builder: (context, ___, ____) {
        final results = _resultsService.successRatesLast10Days();

        if (results.isEmpty) {
          return const Center(child: Text('No habits yet. Add one on Home.'));
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: _hPad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Last ${ResultsService.periodDays} days',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Success rate from completion logs (one day counts once).',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  itemCount: results.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final row = results[index];
                    final color = Color(row.habbit.color);

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    row.habbit.name,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${row.completedDays} of ${row.periodDays} days',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ProgressRing(
                              progress: row.successRate.clamp(0.0, 1.0),
                              color: color,
                              size: 56,
                              strokeWidth: 6,
                              child: Text(
                                '${row.successPercent}%',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
          },
        );
      },
    );
  }
}
