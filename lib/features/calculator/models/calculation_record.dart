class CalculationRecord {
  static int _counter = 0;

  final String id;
  final String equation;
  final String result;
  final DateTime timestamp;

  CalculationRecord({
    String? id,
    required this.equation,
    required this.result,
    DateTime? timestamp,
  })  : id = id ?? '${DateTime.now().microsecondsSinceEpoch}_${++_counter}',
        timestamp = timestamp ?? DateTime.now();

  String get formattedTime {
    final h = timestamp.hour.toString().padLeft(2, '0');
    final m = timestamp.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get formattedDate {
    final y = timestamp.year.toString();
    final m = timestamp.month.toString().padLeft(2, '0');
    final d = timestamp.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'equation': equation,
      'result': result,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory CalculationRecord.fromJson(Map<String, dynamic> json) {
    return CalculationRecord(
      id: json['id'] as String?,
      equation: json['equation'] as String? ?? '',
      result: json['result'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CalculationRecord &&
        other.id == id &&
        other.equation == equation &&
        other.result == result;
  }

  @override
  int get hashCode => Object.hash(id, equation, result);
}
