import 'enums/activity_level_enum.dart';
import 'enums/gender_enum.dart';
import 'enums/goal_enum.dart';

/// Model representing a user's profile and health data
class UserProfile {
  /// Unique identifier for the user
  final String id;

  /// User's full name
  final String name;

  /// User's gender
  final Gender gender;

  /// User's age in years
  final int age;

  /// User's weight in kilograms
  final double weight;

  /// User's height in centimeters
  final double height;

  /// User's activity level
  final ActivityLevel activityLevel;

  /// User's fitness goal
  final Goal goal;

  /// Basal Metabolic Rate - calories burned at rest
  final double bmr;

  /// Total Daily Energy Expenditure
  final double tdee;

  /// Target daily calories based on goal
  final int targetCalories;

  /// Timestamp when profile was created
  final DateTime createdAt;

  /// Timestamp when profile was last updated
  final DateTime updatedAt;

  /// Creates a new UserProfile instance
  const UserProfile({
    required this.id,
    required this.name,
    required this.gender,
    required this.age,
    required this.weight,
    required this.height,
    required this.activityLevel,
    required this.goal,
    required this.bmr,
    required this.tdee,
    required this.targetCalories,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a UserProfile from Supabase JSON data
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      gender: Gender.fromSupabase(json['gender'] as String),
      age: (json['age'] as num).toInt(),
      weight: (json['weight'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      activityLevel: ActivityLevel.fromSupabase(json['activity_level'] as String),
      goal: Goal.fromSupabase(json['goal'] as String),
      bmr: (json['bmr'] as num).toDouble(),
      tdee: (json['tdee'] as num).toDouble(),
      targetCalories: (json['target_calories'] as num).toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Converts UserProfile to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'gender': gender.toSupabase,
      'age': age,
      'weight': weight,
      'height': height,
      'activity_level': activityLevel.toSupabase,
      'goal': goal.toSupabase,
      'bmr': bmr,
      'tdee': tdee,
      'target_calories': targetCalories,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Creates a copy of UserProfile with updated fields
  UserProfile copyWith({
    String? id,
    String? name,
    Gender? gender,
    int? age,
    double? weight,
    double? height,
    ActivityLevel? activityLevel,
    Goal? goal,
    double? bmr,
    double? tdee,
    int? targetCalories,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      activityLevel: activityLevel ?? this.activityLevel,
      goal: goal ?? this.goal,
      bmr: bmr ?? this.bmr,
      tdee: tdee ?? this.tdee,
      targetCalories: targetCalories ?? this.targetCalories,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserProfile &&
        other.id == id &&
        other.name == name &&
        other.gender == gender &&
        other.age == age &&
        other.weight == weight &&
        other.height == height &&
        other.activityLevel == activityLevel &&
        other.goal == goal &&
        other.bmr == bmr &&
        other.tdee == tdee &&
        other.targetCalories == targetCalories &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      name,
      gender,
      age,
      weight,
      height,
      activityLevel,
      goal,
      bmr,
      tdee,
      targetCalories,
      createdAt,
      updatedAt,
    );
  }
}
