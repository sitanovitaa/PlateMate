/// Model representing a weight log entry
class WeightLog {
  /// Unique identifier for the weight log
  final String id;

  /// User ID who logged this weight
  final String userId;

  /// Logged weight in kilograms
  final double weightKg;

  /// Date of the log (local date)
  final DateTime logDate;

  /// Timestamp when the log was recorded
  final DateTime recordedAt;

  /// Optional height snapshot (cm) to keep BMI consistent
  final double? heightCmSnapshot;

  /// Optional note
  final String? notes;

  /// When this log entry was created
  final DateTime createdAt;

  /// When this log entry was last updated
  final DateTime updatedAt;

  const WeightLog({
    required this.id,
    required this.userId,
    required this.weightKg,
    required this.logDate,
    required this.recordedAt,
    required this.heightCmSnapshot,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a WeightLog from Supabase JSON data
  factory WeightLog.fromJson(Map<String, dynamic> json) {
    return WeightLog(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      weightKg: (json['weight_kg'] as num).toDouble(),
      logDate: DateTime.parse(json['log_date'] as String),
      recordedAt: DateTime.parse(json['recorded_at'] as String),
      heightCmSnapshot: json['height_cm_snapshot'] == null
          ? null
          : (json['height_cm_snapshot'] as num).toDouble(),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Converts WeightLog to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'weight_kg': weightKg,
      'log_date': _formatDate(logDate),
      'recorded_at': recordedAt.toIso8601String(),
      'height_cm_snapshot': heightCmSnapshot,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Calculate BMI if height is available (cm)
  double? bmi(double? heightCm) {
    final heightValue = heightCmSnapshot ?? heightCm;
    if (heightValue == null || heightValue <= 0) {
      return null;
    }
    final heightMeters = heightValue / 100;
    return weightKg / (heightMeters * heightMeters);
  }

  /// Creates a copy of WeightLog with updated fields
  WeightLog copyWith({
    String? id,
    String? userId,
    double? weightKg,
    DateTime? logDate,
    DateTime? recordedAt,
    double? heightCmSnapshot,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WeightLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      weightKg: weightKg ?? this.weightKg,
      logDate: logDate ?? this.logDate,
      recordedAt: recordedAt ?? this.recordedAt,
      heightCmSnapshot: heightCmSnapshot ?? this.heightCmSnapshot,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is WeightLog &&
        other.id == id &&
        other.userId == userId &&
        other.weightKg == weightKg &&
        other.logDate == logDate &&
        other.recordedAt == recordedAt &&
        other.heightCmSnapshot == heightCmSnapshot &&
        other.notes == notes &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      userId,
      weightKg,
      logDate,
      recordedAt,
      heightCmSnapshot,
      notes,
      createdAt,
      updatedAt,
    );
  }
}

String _formatDate(DateTime date) {
  final local = DateTime(date.year, date.month, date.day);
  return local.toIso8601String().split('T').first;
}
