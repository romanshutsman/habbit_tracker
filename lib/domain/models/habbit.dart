import 'package:habbit_tracker/core/core.dart';

class Habbit {
  final String id;
  final String name;
  final String description;
  final int color;
  final DateTime remindAt;
  final bool isCompleted;

  Habbit({
    required this.id,
    required this.name,
    required this.description,
    this.color = AppConstants.defaultColor,
    required this.remindAt,
    required this.isCompleted,
  });

  factory Habbit.create({
    required String name,
    required String description,
    int color = AppConstants.defaultColor,
    required DateTime remindAt,
    required bool isCompleted,
  }) {
    return Habbit(
      id: getId(),
      name: name,
      description: description,
      color: color,
      remindAt: remindAt,
      isCompleted: isCompleted,
    );
  }
}
