class HabbitLog {
  final String id;
  final String habbitId;
  final DateTime day;
  final bool completed;
  final DateTime createdAt;
  final bool isManual;

  HabbitLog({
    required this.id,
    required this.habbitId,
    required this.day,
    required this.completed,
    required this.createdAt,
    required this.isManual,
  });
}
