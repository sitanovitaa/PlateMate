import 'enums/meal_type_enum.dart';

/// Model representing a logged food entry
class FoodLog {
  /// Unique identifier for the food log
  final String id;

  /// User ID who logged this food
  final String userId;

  /// Name of the food logged
  final String foodName;

  /// Calories consumed
  final double calories;

  /// Protein in grams
  final double protein;

  /// Carbohydrates in grams
  final double carbs;

  /// Fat in grams
  final double fat;

  /// Serving size consumed
  final String servingSize;

  /// Type of meal (breakfast, lunch, dinner, snack)
  final MealType mealType;

  /// When this food was consumed
  final DateTime loggedAt;

  /// When this log entry was created
  final DateTime createdAt;

  /// Creates a new FoodLog instance
  const FoodLog({
    required this.id,
    required this.userId,
    required this.foodName,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.servingSize,
    required this.mealType,
    required this.loggedAt,
    required this.createdAt,
  });

  /// Creates a FoodLog from Supabase JSON data
  factory FoodLog.fromJson(Map<String, dynamic> json) {
    return FoodLog(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      foodName: json['food_name'] as String,
      calories: (json['calories'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      fat: (json['fat'] as num).toDouble(),
      servingSize: json['serving_size'] as String,
      mealType: MealType.fromSupabase(json['meal_type'] as String),
      loggedAt: DateTime.parse(json['logged_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Converts FoodLog to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'food_name': foodName,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'serving_size': servingSize,
      'meal_type': mealType.toSupabase,
      'logged_at': loggedAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Creates a copy of FoodLog with updated fields
  FoodLog copyWith({
    String? id,
    String? userId,
    String? foodName,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    String? servingSize,
    MealType? mealType,
    DateTime? loggedAt,
    DateTime? createdAt,
  }) {
    return FoodLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      foodName: foodName ?? this.foodName,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      servingSize: servingSize ?? this.servingSize,
      mealType: mealType ?? this.mealType,
      loggedAt: loggedAt ?? this.loggedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is FoodLog &&
        other.id == id &&
        other.userId == userId &&
        other.foodName == foodName &&
        other.calories == calories &&
        other.protein == protein &&
        other.carbs == carbs &&
        other.fat == fat &&
        other.servingSize == servingSize &&
        other.mealType == mealType &&
        other.loggedAt == loggedAt &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      userId,
      foodName,
      calories,
      protein,
      carbs,
      fat,
      servingSize,
      mealType,
      loggedAt,
      createdAt,
    );
  }
}
