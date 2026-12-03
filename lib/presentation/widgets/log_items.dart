import 'package:flutter/material.dart';
import 'package:habbit_tracker/core/core.dart';
import 'package:habbit_tracker/domain/models/model.dart';
import 'package:habbit_tracker/presentation/widgets/add_system_log.dart';
import 'package:habbit_tracker/presentation/widgets/log_filter.dart';
import 'package:habbit_tracker/services/habbit_service.dart';
import 'package:habbit_tracker/services/log_service.dart';
import 'package:hive/hive.dart';

class LogItems extends StatefulWidget {
  const LogItems({super.key});

  @override
  State<LogItems> createState() => _LogItemsState();
}

class _LogItemsState extends State<LogItems> {
  final _logService = LogService();
  final _habbitService = HabbitService();

  String _currentFilter = LogService.logDateFilters.first;

  static const _hPad = 20.0;
  static const _rowPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 10);

  String? _habbitName(String habbitId) {
    for (final h in _habbitService.getHabbitsSync()) {
      if (h.id == habbitId) return h.name;
    }
    return null;
  }

  static String _dateTime(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
      '${TimeFormatter.formatTime(d)}';

  static String _eventType(HabbitLog log) => log.isManual ? 'User' : 'System';

  Widget _logRow(HabbitLog log, {TextStyle? cellStyle}) {
    final name = _habbitName(log.habbitId) ?? log.habbitId;

    return Padding(
      padding: _rowPadding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              name,
              style: cellStyle?.copyWith(fontWeight: FontWeight.w500),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(_eventType(log), style: cellStyle),
          ),
          Expanded(
            flex: 2,
            child: Text('Completed', style: cellStyle),
          ),
          Expanded(
            flex: 3,
            child: Text(_dateTime(log.createdAt), style: cellStyle),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headerStyle = theme.textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w600,
      color: theme.colorScheme.onSurfaceVariant,
    );
    final cellStyle = theme.textTheme.bodySmall;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        LogFilter(
          filterChanged: (f) => setState(() => _currentFilter = f),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _hPad),
          child: Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => showAddSystemLogDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('System log'),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ValueListenableBuilder<Box<dynamic>>(
            valueListenable: _logService.logsListenable(),
            builder: (context, _, __) {
              return ValueListenableBuilder<Box<dynamic>>(
                valueListenable: _habbitService.habitsListenable(),
                builder: (context, ___, ____) {
              final items = _logService.getFilteredLogs(_currentFilter);

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: _hPad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                      ),
                      child: Padding(
                        padding: _rowPadding,
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text('Habit', style: headerStyle),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text('Event type', style: headerStyle),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text('Status', style: headerStyle),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text('Completed at', style: headerStyle),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: items.isEmpty
                          ? const Center(child: Text('No history logs yet.'))
                          : SingleChildScrollView(
                              child: Column(
                                children: [
                                  for (var i = 0; i < items.length; i++) ...[
                                    if (i > 0) const Divider(height: 1),
                                    _logRow(
                                      items[i],
                                      cellStyle: cellStyle,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}