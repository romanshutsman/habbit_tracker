import 'package:habbit_tracker/domain/models/model.dart';
import 'package:habbit_tracker/services/habbit_service.dart';
import 'package:habbit_tracker/services/log_service.dart';

class HabbitSuccessResult {
  const HabbitSuccessResult({
    required this.habbit,
    required this.completedDays,
    required this.periodDays,
  });

  final Habbit habbit;
  final int completedDays;
  final int periodDays;

  double get successRate => completedDays / periodDays;

  int get successPercent => (successRate * 100).round();
}

class ResultsService {
  static const int periodDays = 10;

  final _habbitService = HabbitService();
  final _logService = LogService();

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Distinct completion days for one habit in [start, end] (inclusive).
  static int distinctCompletedDays({
    required String habbitId,
    required List<HabbitLog> logs,
    required DateTime start,
    required DateTime end,
  }) {
    final days = <DateTime>{};
    for (final log in logs) {
      if (log.habbitId != habbitId || !log.completed) continue;
      final day = dateOnly(log.day);
      if (day.isBefore(start) || day.isAfter(end)) continue;
      days.add(day);
    }
    return days.length;
  }

  List<HabbitSuccessResult> successRatesLast10Days() {
    final today = dateOnly(DateTime.now());
    final windowStart = today.subtract(const Duration(days: periodDays - 1));
    final logs = _logService.getLogs();

    return _habbitService.getHabbitsSync().map((habbit) {
      final completedDays = distinctCompletedDays(
        habbitId: habbit.id,
        logs: logs,
        start: windowStart,
        end: today,
      );
      return HabbitSuccessResult(
        habbit: habbit,
        completedDays: completedDays,
        periodDays: periodDays,
      );
    }).toList()..sort((a, b) => b.successRate.compareTo(a.successRate));
  }
}
