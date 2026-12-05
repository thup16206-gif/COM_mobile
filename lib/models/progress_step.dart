class ProgressStep {
  final int id;
  final int commissionId;
  final String name;
  final bool isDone;
  final DateTime? doneDate;

  const ProgressStep({
    required this.id,
    required this.commissionId,
    required this.name,
    required this.isDone,
    this.doneDate,
  });

  factory ProgressStep.fromMap(Map<String, Object?> m) => ProgressStep(
        id: m['id'] as int,
        commissionId: m['commission_id'] as int,
        name: m['step'] as String,
        isDone: (m['is_done'] as int) == 1,
        doneDate: m['done_date'] == null
            ? null
            : DateTime.tryParse(m['done_date'] as String),
      );
}
