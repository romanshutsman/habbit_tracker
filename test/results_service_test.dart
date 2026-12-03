import 'package:flutter_test/flutter_test.dart';
import 'package:habbit_tracker/domain/models/model.dart';
import 'package:habbit_tracker/services/results_service.dart';

HabbitLog _log({
  required String habbitId,
  required DateTime day,
  bool completed = true,
}) {
  return HabbitLog(
    id: 'log-$habbitId-${day.millisecondsSinceEpoch}',
    habbitId: habbitId,
    day: day,
    completed: completed,
    createdAt: day,
    isManual: false,
  );
}

void main() {
  group('HabbitSuccessResult', () {
    test('successRate and successPercent', () {
      final h = Habbit(
        id: '1',
        name: 'Run',
        description: '',
        color: 0xFF0000,
        remindAt: DateTime(2026, 1, 1, 8),
        isCompleted: false,
      );
      final r = HabbitSuccessResult(
        habbit: h,
        completedDays: 7,
        periodDays: 10,
      );
      expect(r.successRate, 0.7);
      expect(r.successPercent, 70);
    });
  });

  group('ResultsService.distinctCompletedDays', () {
    final start = DateTime(2026, 3, 6);
    final end = DateTime(2026, 3, 15);

    test('counts unique days only for matching habit', () {
      final logs = [
        _log(habbitId: 'a', day: DateTime(2026, 3, 10)),
        _log(habbitId: 'a', day: DateTime(2026, 3, 10)),
        _log(habbitId: 'a', day: DateTime(2026, 3, 11)),
        _log(habbitId: 'b', day: DateTime(2026, 3, 11)),
        _log(habbitId: 'a', day: DateTime(2026, 3, 1)),
        _log(habbitId: 'a', day: DateTime(2026, 3, 12), completed: false),
      ];

      expect(
        ResultsService.distinctCompletedDays(
          habbitId: 'a',
          logs: logs,
          start: start,
          end: end,
        ),
        2,
      );
    });

    test('excludes days outside window', () {
      final logs = [
        _log(habbitId: 'a', day: DateTime(2026, 3, 5)),
        _log(habbitId: 'a', day: DateTime(2026, 3, 16)),
      ];

      expect(
        ResultsService.distinctCompletedDays(
          habbitId: 'a',
          logs: logs,
          start: start,
          end: end,
        ),
        0,
      );
    });
  });
}
