/// Model representing a food item with nutritional information
class Food {
  /// Unique identifier for the food
  final String id;

  /// Name of the food
  final String name;

  /// Calories per serving
  final double calories;

  /// Protein in grams per serving
  final double protein;

  /// Carbohydrates in grams per serving
  final double carbs;

  /// Fat in grams per serving
  final double fat;

  /// Serving size description (e.g., "100g", "1 cup", "1 piece")
  final String servingSize;

  /// Optional image URL for the food
  final String? imageUrl;

  /// Creates a new Food instance
  const Food({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.servingSize,
    this.imageUrl,
  });

  /// Creates a Food from Supabase JSON data
  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      id: json['id'] as String,
      name: json['name'] as String,
      calories: (json['calories'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      fat: (json['fat'] as num).toDouble(),
      servingSize: json['serving_size'] as String,
      imageUrl: json['image_url'] as String?,
    );
  }

  /// Converts Food to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'serving_size': servingSize,
      'image_url': imageUrl,
    };
  }

  /// Scales nutrition values by a multiplier
  /// 
  /// Example: if servingSize is "100g" and multiplier is 2.0,
  /// returns a new Food with doubled nutrition values
  Food scaleByServing(double multiplier) {
    return Food(
      id: id,
      name: name,
      calories: calories * multiplier,
      protein: protein * multiplier,
      carbs: carbs * multiplier,
      fat: fat * multiplier,
      servingSize: servingSize,
      imageUrl: imageUrl,
    );
  }

  /// Creates a copy of Food with updated fields
  Food copyWith({
    String? id,
    String? name,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    String? servingSize,
    String? imageUrl,
  }) {
    return Food(
      id: id ?? this.id,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      servingSize: servingSize ?? this.servingSize,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Food &&
        other.id == id &&
        other.name == name &&
        other.calories == calories &&
        other.protein == protein &&
        other.carbs == carbs &&
        other.fat == fat &&
        other.servingSize == servingSize &&
        other.imageUrl == imageUrl;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      name,
      calories,
      protein,
      carbs,
      fat,
      servingSize,
      imageUrl,
    );
  }
}
