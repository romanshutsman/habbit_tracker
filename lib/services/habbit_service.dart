import 'package:flutter/foundation.dart';
import 'package:habbit_tracker/core/core.dart';
import 'package:habbit_tracker/domain/models/habbit.dart';
import 'package:habbit_tracker/services/hive_service.dart';
import 'package:habbit_tracker/services/log_service.dart';
import 'package:habbit_tracker/services/notification_service.dart';
import 'package:hive/hive.dart';

import '../domain/models/model.dart';

class HabbitService {
  final key = StoreConstants.habbitsKey;

  final _hiveSerive = HiveService();
  final _logSerive = LogService();
  final _notifications = NotificationService();

  List<Habbit> getHabbitsSync() {
    final stored = _hiveSerive.get(key);
    if (stored is! List) return [];
    return stored.whereType<Habbit>().toList();
  }

  Future<List<Habbit>> getHabbits() async => getHabbitsSync();

  Future<void> createHabbit(Habbit newHabbit) async {
    final habbits = [...getHabbitsSync(), newHabbit];
    await _hiveSerive.put(key, habbits);
    await _notifications.scheduleHabbit(newHabbit);
  }

  Future<void> editHabbit(Habbit updatedHabbit) async {
    final habbits = await getHabbits();

    final updatedHabbits = habbits.map((h) {
      return h.id == updatedHabbit.id ? updatedHabbit : h;
    }).toList();

    await _hiveSerive.put(key, updatedHabbits);
    if (updatedHabbit.isCompleted) {
      await _notifications.cancelHabbit(updatedHabbit.id);
    } else {
      await _notifications.scheduleHabbit(updatedHabbit);
    }
  }

  Future<void> deleteHabbit(Habbit habbit) async {
    final habbits = await getHabbits();

    habbits.removeWhere((h) => h.id == habbit.id);

    await _hiveSerive.put(key, habbits);
    await _notifications.cancelHabbit(habbit.id);
  }

  DateTime _dateOnly(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);

  /// Complete once: no uncheck; writes audit log when marking done.
  Future<void> completeHabbit(Habbit habbit) async {
    if (habbit.isCompleted) return;

    final today = _dateOnly(DateTime.now());
    final alreadyLoggedToday = _logSerive.getLogs().any(
      (l) =>
          l.habbitId == habbit.id &&
          _dateOnly(l.day) == today &&
          l.completed,
    );
    if (alreadyLoggedToday) return;

    await editHabbit(
      Habbit(
        id: habbit.id,
        name: habbit.name,
        description: habbit.description,
        color: habbit.color,
        remindAt: habbit.remindAt,
        isCompleted: true,
      ),
    );

    await _logSerive.createLog(
      HabbitLog(
        id: getId(),
        habbitId: habbit.id,
        day: today,
        completed: true,
        createdAt: DateTime.now(),
        isManual: true,
      ),
    );
  }

  ValueListenable<Box<dynamic>> habitsListenable() {
    return _hiveSerive.getListenable(StoreConstants.habbitsKey);
  }
}
