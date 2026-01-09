/// Model representing a water intake log entry
class WaterLog {
  /// Unique identifier for the water log
  final String id;

  /// User ID who logged this water intake
  final String userId;

  /// Number of glasses consumed
  final int glasses;

  /// When this water was consumed
  final DateTime loggedAt;

  /// When this log entry was created
  final DateTime createdAt;

  /// When this log entry was last updated
  final DateTime updatedAt;

  /// Creates a new WaterLog instance
  const WaterLog({
    required this.id,
    required this.userId,
    required this.glasses,
    required this.loggedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a WaterLog from Supabase JSON data
  factory WaterLog.fromJson(Map<String, dynamic> json) {
    return WaterLog(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      glasses: (json['glasses'] as num).toInt(),
      loggedAt: DateTime.parse(json['logged_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Converts WaterLog to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'glasses': glasses,
      'logged_at': loggedAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Creates a copy of WaterLog with updated fields
  WaterLog copyWith({
    String? id,
    String? userId,
    int? glasses,
    DateTime? loggedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WaterLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      glasses: glasses ?? this.glasses,
      loggedAt: loggedAt ?? this.loggedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is WaterLog &&
        other.id == id &&
        other.userId == userId &&
        other.glasses == glasses &&
        other.loggedAt == loggedAt &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      userId,
      glasses,
      loggedAt,
      createdAt,
      updatedAt,
    );
  }
}
