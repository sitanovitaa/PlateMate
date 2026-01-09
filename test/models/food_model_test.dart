import 'package:flutter_test/flutter_test.dart';
import 'package:platemate/models/food_model.dart';

void main() {
  group('Food Model', () {
    group('Constructor', () {
      test('creates Food instance with all required fields', () {
        // Arrange & Act
        const food = Food(
          id: '1',
          name: 'Chicken Breast',
          calories: 165,
          protein: 31,
          carbs: 0,
          fat: 3.6,
          servingSize: '100g',
        );

        // Assert
        expect(food.id, '1');
        expect(food.name, 'Chicken Breast');
        expect(food.calories, 165);
        expect(food.protein, 31);
        expect(food.carbs, 0);
        expect(food.fat, 3.6);
        expect(food.servingSize, '100g');
        expect(food.imageUrl, isNull);
      });

      test('creates Food instance with optional imageUrl', () {
        // Arrange & Act
        const food = Food(
          id: '2',
          name: 'Apple',
          calories: 52,
          protein: 0.3,
          carbs: 14,
          fat: 0.2,
          servingSize: '1 medium',
          imageUrl: 'https://example.com/apple.jpg',
        );

        // Assert
        expect(food.imageUrl, 'https://example.com/apple.jpg');
      });
    });

    group('fromJson', () {
      test('creates Food from JSON with all fields', () {
        // Arrange
        final json = {
          'id': '1',
          'name': 'Rice',
          'calories': 130,
          'protein': 2.7,
          'carbs': 28.2,
          'fat': 0.3,
          'serving_size': '100g',
          'image_url': 'https://example.com/rice.jpg',
        };

        // Act
        final food = Food.fromJson(json);

        // Assert
        expect(food.id, '1');
        expect(food.name, 'Rice');
        expect(food.calories, 130);
        expect(food.protein, 2.7);
        expect(food.carbs, 28.2);
        expect(food.fat, 0.3);
        expect(food.servingSize, '100g');
        expect(food.imageUrl, 'https://example.com/rice.jpg');
      });

      test('creates Food from JSON without imageUrl', () {
        // Arrange
        final json = {
          'id': '2',
          'name': 'Egg',
          'calories': 155,
          'protein': 13,
          'carbs': 1.1,
          'fat': 11,
          'serving_size': '1 large',
          'image_url': null,
        };

        // Act
        final food = Food.fromJson(json);

        // Assert
        expect(food.imageUrl, isNull);
      });

      test('handles integer values from JSON (converts to double)', () {
        // Arrange - JSON might have integers instead of doubles
        final json = {
          'id': '3',
          'name': 'Banana',
          'calories': 89, // int
          'protein': 1, // int
          'carbs': 23, // int
          'fat': 0, // int
          'serving_size': '1 medium',
          'image_url': null,
        };

        // Act
        final food = Food.fromJson(json);

        // Assert
        expect(food.calories, 89.0);
        expect(food.protein, 1.0);
        expect(food.carbs, 23.0);
        expect(food.fat, 0.0);
      });

      test('handles decimal values from JSON', () {
        // Arrange
        final json = {
          'id': '4',
          'name': 'Salmon',
          'calories': 208.5,
          'protein': 20.5,
          'carbs': 0.0,
          'fat': 13.42,
          'serving_size': '100g',
          'image_url': null,
        };

        // Act
        final food = Food.fromJson(json);

        // Assert
        expect(food.calories, 208.5);
        expect(food.protein, 20.5);
        expect(food.carbs, 0.0);
        expect(food.fat, 13.42);
      });
    });

    group('toJson', () {
      test('converts Food to JSON with all fields', () {
        // Arrange
        const food = Food(
          id: '1',
          name: 'Broccoli',
          calories: 34,
          protein: 2.8,
          carbs: 7,
          fat: 0.4,
          servingSize: '100g',
          imageUrl: 'https://example.com/broccoli.jpg',
        );

        // Act
        final json = food.toJson();

        // Assert
        expect(json['id'], '1');
        expect(json['name'], 'Broccoli');
        expect(json['calories'], 34);
        expect(json['protein'], 2.8);
        expect(json['carbs'], 7);
        expect(json['fat'], 0.4);
        expect(json['serving_size'], '100g');
        expect(json['image_url'], 'https://example.com/broccoli.jpg');
      });

      test('converts Food to JSON with null imageUrl', () {
        // Arrange
        const food = Food(
          id: '2',
          name: 'Spinach',
          calories: 23,
          protein: 2.9,
          carbs: 3.6,
          fat: 0.4,
          servingSize: '100g',
        );

        // Act
        final json = food.toJson();

        // Assert
        expect(json['image_url'], isNull);
      });

      test('JSON round-trip preserves data', () {
        // Arrange
        const original = Food(
          id: '5',
          name: 'Avocado',
          calories: 160,
          protein: 2,
          carbs: 8.5,
          fat: 14.7,
          servingSize: '100g',
          imageUrl: 'https://example.com/avocado.jpg',
        );

        // Act
        final json = original.toJson();
        final reconstructed = Food.fromJson(json);

        // Assert
        expect(reconstructed, original);
        expect(reconstructed.id, original.id);
        expect(reconstructed.name, original.name);
        expect(reconstructed.calories, original.calories);
        expect(reconstructed.protein, original.protein);
        expect(reconstructed.carbs, original.carbs);
        expect(reconstructed.fat, original.fat);
        expect(reconstructed.servingSize, original.servingSize);
        expect(reconstructed.imageUrl, original.imageUrl);
      });
    });

    group('scaleByServing', () {
      test('scales nutrition values by multiplier', () {
        // Arrange
        const food = Food(
          id: '1',
          name: 'Rice',
          calories: 130,
          protein: 2.7,
          carbs: 28.2,
          fat: 0.3,
          servingSize: '100g',
        );

        // Act - double serving
        final scaled = food.scaleByServing(2.0);

        // Assert
        expect(scaled.id, food.id);
        expect(scaled.name, food.name);
        expect(scaled.servingSize, food.servingSize);
        expect(scaled.imageUrl, food.imageUrl);
        expect(scaled.calories, 260); // 130 * 2
        expect(scaled.protein, 5.4); // 2.7 * 2
        expect(scaled.carbs, 56.4); // 28.2 * 2
        expect(scaled.fat, 0.6); // 0.3 * 2
      });

      test('scales by 0.5 multiplier (half serving)', () {
        // Arrange
        const food = Food(
          id: '2',
          name: 'Chicken',
          calories: 200,
          protein: 30,
          carbs: 0,
          fat: 8,
          servingSize: '100g',
        );

        // Act
        final scaled = food.scaleByServing(0.5);

        // Assert
        expect(scaled.calories, 100);
        expect(scaled.protein, 15);
        expect(scaled.carbs, 0);
        expect(scaled.fat, 4);
      });

      test('scales by 1.5 multiplier (one and a half servings)', () {
        // Arrange
        const food = Food(
          id: '3',
          name: 'Pasta',
          calories: 150,
          protein: 5,
          carbs: 30,
          fat: 1,
          servingSize: '100g',
        );

        // Act
        final scaled = food.scaleByServing(1.5);

        // Assert
        expect(scaled.calories, 225);
        expect(scaled.protein, 7.5);
        expect(scaled.carbs, 45);
        expect(scaled.fat, 1.5);
      });

      test('scales by 1.0 multiplier returns same values', () {
        // Arrange
        const food = Food(
          id: '4',
          name: 'Apple',
          calories: 52,
          protein: 0.3,
          carbs: 14,
          fat: 0.2,
          servingSize: '1 medium',
        );

        // Act
        final scaled = food.scaleByServing(1.0);

        // Assert
        expect(scaled.calories, food.calories);
        expect(scaled.protein, food.protein);
        expect(scaled.carbs, food.carbs);
        expect(scaled.fat, food.fat);
      });

      test('scales with decimal multiplier', () {
        // Arrange
        const food = Food(
          id: '5',
          name: 'Bread',
          calories: 265,
          protein: 9,
          carbs: 49,
          fat: 3.2,
          servingSize: '100g',
        );

        // Act
        final scaled = food.scaleByServing(0.75);

        // Assert
        expect(scaled.calories, closeTo(198.75, 0.01));
        expect(scaled.protein, closeTo(6.75, 0.01));
        expect(scaled.carbs, closeTo(36.75, 0.01));
        expect(scaled.fat, closeTo(2.4, 0.01));
      });

      test('does not modify original Food instance', () {
        // Arrange
        const food = Food(
          id: '6',
          name: 'Milk',
          calories: 61,
          protein: 3.2,
          carbs: 4.8,
          fat: 3.3,
          servingSize: '100ml',
        );

        // Act
        final scaled = food.scaleByServing(2.0);

        // Assert - original unchanged
        expect(food.calories, 61);
        expect(food.protein, 3.2);
        expect(food.carbs, 4.8);
        expect(food.fat, 3.3);
        
        // Scaled has new values
        expect(scaled.calories, 122);
        expect(scaled.protein, 6.4);
      });

      test('preserves imageUrl when scaling', () {
        // Arrange
        const food = Food(
          id: '7',
          name: 'Orange',
          calories: 47,
          protein: 0.9,
          carbs: 12,
          fat: 0.1,
          servingSize: '1 medium',
          imageUrl: 'https://example.com/orange.jpg',
        );

        // Act
        final scaled = food.scaleByServing(2.0);

        // Assert
        expect(scaled.imageUrl, food.imageUrl);
      });
    });

    group('copyWith', () {
      test('creates copy with updated single field', () {
        // Arrange
        const food = Food(
          id: '1',
          name: 'Tomato',
          calories: 18,
          protein: 0.9,
          carbs: 3.9,
          fat: 0.2,
          servingSize: '100g',
        );

        // Act
        final updated = food.copyWith(name: 'Cherry Tomato');

        // Assert
        expect(updated.id, food.id);
        expect(updated.name, 'Cherry Tomato');
        expect(updated.calories, food.calories);
        expect(updated.protein, food.protein);
        expect(updated.carbs, food.carbs);
        expect(updated.fat, food.fat);
        expect(updated.servingSize, food.servingSize);
      });

      test('creates copy with multiple updated fields', () {
        // Arrange
        const food = Food(
          id: '2',
          name: 'Potato',
          calories: 77,
          protein: 2,
          carbs: 17,
          fat: 0.1,
          servingSize: '100g',
        );

        // Act
        final updated = food.copyWith(
          calories: 80,
          protein: 2.5,
          carbs: 18,
        );

        // Assert
        expect(updated.id, food.id);
        expect(updated.name, food.name);
        expect(updated.calories, 80);
        expect(updated.protein, 2.5);
        expect(updated.carbs, 18);
        expect(updated.fat, food.fat);
      });

      test('creates copy with no changes when no parameters provided', () {
        // Arrange
        const food = Food(
          id: '3',
          name: 'Carrot',
          calories: 41,
          protein: 0.9,
          carbs: 10,
          fat: 0.2,
          servingSize: '100g',
        );

        // Act
        final copy = food.copyWith();

        // Assert
        expect(copy, food);
      });

      test('creates copy with updated imageUrl', () {
        // Arrange
        const food = Food(
          id: '4',
          name: 'Cucumber',
          calories: 15,
          protein: 0.7,
          carbs: 3.6,
          fat: 0.1,
          servingSize: '100g',
        );

        // Act
        final updated = food.copyWith(
          imageUrl: 'https://example.com/cucumber.jpg',
        );

        // Assert
        expect(updated.imageUrl, 'https://example.com/cucumber.jpg');
        expect(food.imageUrl, isNull);
      });
    });

    group('Equality', () {
      test('two Food instances with same values are equal', () {
        // Arrange
        const food1 = Food(
          id: '1',
          name: 'Apple',
          calories: 52,
          protein: 0.3,
          carbs: 14,
          fat: 0.2,
          servingSize: '1 medium',
        );

        const food2 = Food(
          id: '1',
          name: 'Apple',
          calories: 52,
          protein: 0.3,
          carbs: 14,
          fat: 0.2,
          servingSize: '1 medium',
        );

        // Assert
        expect(food1, food2);
        expect(food1 == food2, true);
      });

      test('two Food instances with different values are not equal', () {
        // Arrange
        const food1 = Food(
          id: '1',
          name: 'Apple',
          calories: 52,
          protein: 0.3,
          carbs: 14,
          fat: 0.2,
          servingSize: '1 medium',
        );

        const food2 = Food(
          id: '2',
          name: 'Banana',
          calories: 89,
          protein: 1.1,
          carbs: 23,
          fat: 0.3,
          servingSize: '1 medium',
        );

        // Assert
        expect(food1, isNot(food2));
        expect(food1 == food2, false);
      });

      test('Food instances with different imageUrl are not equal', () {
        // Arrange
        const food1 = Food(
          id: '1',
          name: 'Apple',
          calories: 52,
          protein: 0.3,
          carbs: 14,
          fat: 0.2,
          servingSize: '1 medium',
          imageUrl: 'url1',
        );

        const food2 = Food(
          id: '1',
          name: 'Apple',
          calories: 52,
          protein: 0.3,
          carbs: 14,
          fat: 0.2,
          servingSize: '1 medium',
          imageUrl: 'url2',
        );

        // Assert
        expect(food1, isNot(food2));
      });

      test('hashCode is consistent with equality', () {
        // Arrange
        const food1 = Food(
          id: '1',
          name: 'Orange',
          calories: 47,
          protein: 0.9,
          carbs: 12,
          fat: 0.1,
          servingSize: '1 medium',
        );

        const food2 = Food(
          id: '1',
          name: 'Orange',
          calories: 47,
          protein: 0.9,
          carbs: 12,
          fat: 0.1,
          servingSize: '1 medium',
        );

        // Assert
        expect(food1.hashCode, food2.hashCode);
      });
    });

    group('Real-world Examples', () {
      test('models complete meal component', () {
        // Rice as a meal component
        const rice = Food(
          id: 'food_001',
          name: 'Nasi Putih',
          calories: 130,
          protein: 2.7,
          carbs: 28.2,
          fat: 0.3,
          servingSize: '100g',
        );

        expect(rice.id, isNotEmpty);
        expect(rice.calories, greaterThan(0));
      });

      test('models food with image', () {
        const chicken = Food(
          id: 'food_002',
          name: 'Ayam Goreng',
          calories: 246,
          protein: 27,
          carbs: 0,
          fat: 15,
          servingSize: '100g',
          imageUrl: 'https://storage.supabase.co/foods/chicken.jpg',
        );

        expect(chicken.imageUrl, isNotNull);
        expect(chicken.imageUrl, contains('https://'));
      });

      test('calculates nutrition for custom portion', () {
        // User wants to log 150g of rice (1.5 servings)
        const rice = Food(
          id: 'food_001',
          name: 'Nasi Putih',
          calories: 130,
          protein: 2.7,
          carbs: 28.2,
          fat: 0.3,
          servingSize: '100g',
        );

        final portion = rice.scaleByServing(1.5);

        expect(portion.calories, 195); // 130 * 1.5
        expect(portion.protein, closeTo(4.05, 0.01)); // 2.7 * 1.5
      });
    });
  });
}
