import 'package:flutter_test/flutter_test.dart';
import 'package:habbit_tracker/core/core.dart';
import 'package:habbit_tracker/domain/models/model.dart';
import 'package:habbit_tracker/services/hive_service.dart';
import 'package:habbit_tracker/services/log_service.dart';

import 'hive_test_support.dart';

void main() {
  group('LogService.filterCutoff', () {
    final now = DateTime(2026, 3, 15, 12);

    test('3 days', () {
      final cutoff = LogService.filterCutoff('3 days', now);
      expect(cutoff, DateTime(2026, 3, 12, 12));
    });

    test('7 days', () {
      final cutoff = LogService.filterCutoff('7 days', now);
      expect(cutoff, DateTime(2026, 3, 8, 12));
    });

    test('1 month calendar', () {
      final cutoff = LogService.filterCutoff('1 month', now);
      expect(cutoff, DateTime(2026, 2, 15));
    });
  });

  group('LogService with Hive', () {
    final logService = LogService();
    final hive = HiveService();

    setUpAll(() async {
      await initHiveForTests();
    });

    setUp(() async {
      await resetHive();
    });

    test('createLog and getLogs round-trip', () async {
      final entry = HabbitLog(
        id: 'log-1',
        habbitId: 'h-1',
        day: DateTime(2026, 3, 10),
        completed: true,
        createdAt: DateTime(2026, 3, 10, 9),
        isManual: true,
      );
      await logService.createLog(entry);

      final logs = logService.getLogs();
      expect(logs, hasLength(1));
      expect(logs.first.id, 'log-1');
      expect(logs.first.isManual, isTrue);
    });

    test('getFilteredLogs hides old and incomplete logs', () async {
      final recent = DateTime.now().subtract(const Duration(hours: 1));
      final old = DateTime.now().subtract(const Duration(days: 30));

      await logService.createLog(
        HabbitLog(
          id: 'recent',
          habbitId: 'h-1',
          day: recent,
          completed: true,
          createdAt: recent,
          isManual: false,
        ),
      );
      await logService.createLog(
        HabbitLog(
          id: 'old',
          habbitId: 'h-1',
          day: old,
          completed: true,
          createdAt: old,
          isManual: false,
        ),
      );
      await logService.createLog(
        HabbitLog(
          id: 'skip',
          habbitId: 'h-1',
          day: recent,
          completed: false,
          createdAt: recent,
          isManual: false,
        ),
      );

      final filtered = logService.getFilteredLogs('3 days');
      expect(filtered.map((l) => l.id), ['recent']);
    });

    test('createSystemLog validates habit and stores system log', () async {
      const habitId = 'habit-abc';
      await hive.put(StoreConstants.habbitsKey, [
        Habbit(
          id: habitId,
          name: 'Read',
          description: '',
          remindAt: DateTime(2026, 1, 1, 8),
          isCompleted: false,
        ),
      ]);

      final at = DateTime.now().subtract(const Duration(days: 1));
      await logService.createSystemLog(habbitId: habitId, completedAt: at);

      final logs = logService.getLogs();
      expect(logs, hasLength(1));
      expect(logs.first.habbitId, habitId);
      expect(logs.first.isManual, isFalse);
      expect(logs.first.completed, isTrue);

      await expectLater(
        logService.createSystemLog(habbitId: 'missing', completedAt: at),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
