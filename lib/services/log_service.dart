import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:habbit_tracker/core/core.dart';
import 'package:habbit_tracker/domain/models/model.dart';

import 'hive_service.dart';

class LogService {
  final key = StoreConstants.logsKey;

  final _hiveSerive = HiveService();

  List<HabbitLog> getLogs() {
    final stored = _hiveSerive.get(key);
    if (stored is! List) return [];
    return stored.whereType<HabbitLog>().toList();
  }

  static const logDateFilters = ['3 days', '7 days', '1 month', '3 months'];

  bool _habbitExists(String habbitId) {
    final stored = _hiveSerive.get(StoreConstants.habbitsKey);
    if (stored is! List) return false;
    return stored.whereType<Habbit>().any((h) => h.id == habbitId);
  }

  /// Cutoff for history date filters (inclusive window ends at [now]).
  static DateTime filterCutoff(String filter, DateTime now) {
    switch (filter) {
      case '7 days':
        return now.subtract(const Duration(days: 7));
      case '1 month':
        return DateTime(now.year, now.month - 1, now.day);
      case '3 months':
        return DateTime(now.year, now.month - 3, now.day);
      case '3 days':
      default:
        return now.subtract(const Duration(days: 3));
    }
  }

  /// Completed logs in the selected date range, newest first.
  List<HabbitLog> getFilteredLogs(String filter) {
    final cutoff = filterCutoff(filter, DateTime.now());
    final list = getLogs()
        .where((log) => log.completed && !log.createdAt.isBefore(cutoff))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> createLog(HabbitLog newLog) async {
    final habbits = [...getLogs(), newLog];
    await _hiveSerive.put(key, habbits);
  }

  /// Backfill / system entry: always completed, event type System (`isManual: false`).
  Future<void> createSystemLog({
    required String habbitId,
    required DateTime completedAt,
  }) async {
    if (!_habbitExists(habbitId)) {
      throw ArgumentError('Habit not found');
    }
    if (completedAt.isAfter(DateTime.now())) {
      throw ArgumentError('Completion time cannot be in the future');
    }

    final day = DateTime(
      completedAt.year,
      completedAt.month,
      completedAt.day,
    );

    await createLog(
      HabbitLog(
        id: getId(),
        habbitId: habbitId,
        day: day,
        completed: true,
        createdAt: completedAt,
        isManual: false,
      ),
    );
  }

  Future<void> deleteLog(Habbit habbit) async {
    final logs = getLogs();

    logs.removeWhere((h) => h.id == habbit.id);

    await _hiveSerive.put(key, logs);
  }

  ValueListenable<Box<dynamic>> logsListenable() {
    return _hiveSerive.getListenable(StoreConstants.logsKey);
  }
}
