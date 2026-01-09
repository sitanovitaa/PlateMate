import 'package:flutter_test/flutter_test.dart';
import 'package:platemate/models/enums/goal_enum.dart';
import 'package:platemate/utils/calorie_target_calculator.dart';

void main() {
  group('CalorieTargetCalculator', () {
    const baseTDEE = 2000.0;

    group('Calorie Target Calculation', () {
      test('calculates target for lose weight goal (TDEE - 500)', () {
        // Arrange
        const goal = Goal.lose;
        const expectedTarget = 2000.0 - 500; // 1500.0

        // Act
        final target = CalorieTargetCalculator.calculate(
          tdee: baseTDEE,
          goal: goal,
        );

        // Assert
        expect(target, expectedTarget);
        expect(target, 1500.0);
      });

      test('calculates target for maintain weight goal (TDEE + 0)', () {
        // Arrange
        const goal = Goal.maintain;
        const expectedTarget = 2000.0; // No change

        // Act
        final target = CalorieTargetCalculator.calculate(
          tdee: baseTDEE,
          goal: goal,
        );

        // Assert
        expect(target, expectedTarget);
        expect(target, 2000.0);
      });

      test('calculates target for gain weight goal (TDEE + 500)', () {
        // Arrange
        const goal = Goal.gain;
        const expectedTarget = 2000.0 + 500; // 2500.0

        // Act
        final target = CalorieTargetCalculator.calculate(
          tdee: baseTDEE,
          goal: goal,
        );

        // Assert
        expect(target, expectedTarget);
        expect(target, 2500.0);
      });
    });

    group('Different TDEE Values', () {
      test('calculates target for low TDEE with lose goal', () {
        // Arrange
        const tdee = 1500.0;
        const goal = Goal.lose;
        const expectedTarget = 1500.0 - 500; // 1000.0

        // Act
        final target = CalorieTargetCalculator.calculate(
          tdee: tdee,
          goal: goal,
        );

        // Assert
        expect(target, expectedTarget);
      });

      test('calculates target for high TDEE with gain goal', () {
        // Arrange
        const tdee = 3000.0;
        const goal = Goal.gain;
        const expectedTarget = 3000.0 + 500; // 3500.0

        // Act
        final target = CalorieTargetCalculator.calculate(
          tdee: tdee,
          goal: goal,
        );

        // Assert
        expect(target, expectedTarget);
      });

      test('calculates target for decimal TDEE', () {
        // Arrange
        const tdee = 2325.75;
        const goal = Goal.lose;
        const expectedTarget = 2325.75 - 500; // 1825.75

        // Act
        final target = CalorieTargetCalculator.calculate(
          tdee: tdee,
          goal: goal,
        );

        // Assert
        expect(target, expectedTarget);
        expect(target, closeTo(1825.75, 0.01));
      });
    });

    group('Goal Adjustments Verification', () {
      test('verifies Goal enum calorie adjustments are correct', () {
        // Assert
        expect(Goal.lose.calorieAdjustment, -500);
        expect(Goal.maintain.calorieAdjustment, 0);
        expect(Goal.gain.calorieAdjustment, 500);
      });

      test('lose and gain goals have symmetric adjustments', () {
        // Arrange
        const tdee = 2200.0;

        // Act
        final loseTarget = CalorieTargetCalculator.calculate(
          tdee: tdee,
          goal: Goal.lose,
        );
        final maintainTarget = CalorieTargetCalculator.calculate(
          tdee: tdee,
          goal: Goal.maintain,
        );
        final gainTarget = CalorieTargetCalculator.calculate(
          tdee: tdee,
          goal: Goal.gain,
        );

        // Assert
        expect(maintainTarget - loseTarget, 500);
        expect(gainTarget - maintainTarget, 500);
        expect(gainTarget - loseTarget, 1000);
      });
    });

    group('Macro Calculation', () {
      test('calculates macros with correct ratios (30% protein, 40% carbs, 30% fat)', () {
        // Arrange
        const targetCalories = 2000.0;

        // Expected calculations:
        // Protein: 2000 * 0.30 = 600 cal / 4 = 150g
        // Carbs: 2000 * 0.40 = 800 cal / 4 = 200g
        // Fat: 2000 * 0.30 = 600 cal / 9 = 66.67g

        // Act
        final macros = CalorieTargetCalculator.calculateMacros(
          targetCalories: targetCalories,
        );

        // Assert
        expect(macros['protein'], 150.0);
        expect(macros['carbs'], 200.0);
        expect(macros['fat'], closeTo(66.67, 0.01));
      });

      test('calculates macros for low calorie target', () {
        // Arrange
        const targetCalories = 1200.0;

        // Expected:
        // Protein: 1200 * 0.30 = 360 / 4 = 90g
        // Carbs: 1200 * 0.40 = 480 / 4 = 120g
        // Fat: 1200 * 0.30 = 360 / 9 = 40g

        // Act
        final macros = CalorieTargetCalculator.calculateMacros(
          targetCalories: targetCalories,
        );

        // Assert
        expect(macros['protein'], 90.0);
        expect(macros['carbs'], 120.0);
        expect(macros['fat'], 40.0);
      });

      test('calculates macros for high calorie target', () {
        // Arrange
        const targetCalories = 3000.0;

        // Expected:
        // Protein: 3000 * 0.30 = 900 / 4 = 225g
        // Carbs: 3000 * 0.40 = 1200 / 4 = 300g
        // Fat: 3000 * 0.30 = 900 / 9 = 100g

        // Act
        final macros = CalorieTargetCalculator.calculateMacros(
          targetCalories: targetCalories,
        );

        // Assert
        expect(macros['protein'], 225.0);
        expect(macros['carbs'], 300.0);
        expect(macros['fat'], 100.0);
      });

      test('calculates macros for decimal calorie values', () {
        // Arrange
        const targetCalories = 1825.75;

        // Expected:
        // Protein: 1825.75 * 0.30 = 547.725 / 4 = 136.93125
        // Carbs: 1825.75 * 0.40 = 730.3 / 4 = 182.575
        // Fat: 1825.75 * 0.30 = 547.725 / 9 = 60.858333...

        // Act
        final macros = CalorieTargetCalculator.calculateMacros(
          targetCalories: targetCalories,
        );

        // Assert
        expect(macros['protein'], closeTo(136.93, 0.01));
        expect(macros['carbs'], closeTo(182.58, 0.01));
        expect(macros['fat'], closeTo(60.86, 0.01));
      });

      test('verifies macro map contains all required keys', () {
        // Act
        final macros = CalorieTargetCalculator.calculateMacros(
          targetCalories: 2000.0,
        );

        // Assert
        expect(macros.containsKey('protein'), true);
        expect(macros.containsKey('carbs'), true);
        expect(macros.containsKey('fat'), true);
        expect(macros.length, 3);
      });
    });

    group('Macro Ratio Validation', () {
      test('verifies protein + carbs + fat calories equal target calories', () {
        // Arrange
        const targetCalories = 2000.0;

        // Act
        final macros = CalorieTargetCalculator.calculateMacros(
          targetCalories: targetCalories,
        );

        // Calculate total calories from macros
        final proteinCals = macros['protein']! * 4;
        final carbsCals = macros['carbs']! * 4;
        final fatCals = macros['fat']! * 9;
        final totalCals = proteinCals + carbsCals + fatCals;

        // Assert
        expect(totalCals, closeTo(targetCalories, 0.1));
      });

      test('verifies macro percentages are correct (30-40-30)', () {
        // Arrange
        const targetCalories = 2500.0;

        // Act
        final macros = CalorieTargetCalculator.calculateMacros(
          targetCalories: targetCalories,
        );

        // Calculate percentages
        final proteinCals = macros['protein']! * 4;
        final carbsCals = macros['carbs']! * 4;
        final fatCals = macros['fat']! * 9;

        final proteinPercent = proteinCals / targetCalories;
        final carbsPercent = carbsCals / targetCalories;
        final fatPercent = fatCals / targetCalories;

        // Assert
        expect(proteinPercent, closeTo(0.30, 0.001));
        expect(carbsPercent, closeTo(0.40, 0.001));
        expect(fatPercent, closeTo(0.30, 0.001));
        expect(proteinPercent + carbsPercent + fatPercent, closeTo(1.0, 0.001));
      });

      test('verifies carbs allocation is highest (40%)', () {
        // Arrange
        const targetCalories = 2000.0;

        // Act
        final macros = CalorieTargetCalculator.calculateMacros(
          targetCalories: targetCalories,
        );

        final proteinCals = macros['protein']! * 4;
        final carbsCals = macros['carbs']! * 4;
        final fatCals = macros['fat']! * 9;

        // Assert
        expect(carbsCals, greaterThan(proteinCals));
        expect(carbsCals, greaterThan(fatCals));
      });

      test('verifies protein and fat have equal calorie allocation (30% each)', () {
        // Arrange
        const targetCalories = 2000.0;

        // Act
        final macros = CalorieTargetCalculator.calculateMacros(
          targetCalories: targetCalories,
        );

        final proteinCals = macros['protein']! * 4;
        final fatCals = macros['fat']! * 9;

        // Assert
        expect(proteinCals, closeTo(fatCals, 0.1));
      });
    });

    group('Edge Cases', () {
      test('handles very low calorie target', () {
        // Arrange
        const tdee = 1200.0;
        const goal = Goal.lose;

        // Act
        final target = CalorieTargetCalculator.calculate(
          tdee: tdee,
          goal: goal,
        );

        // Assert
        expect(target, 700.0);
        // Note: In real app, should have minimum threshold (e.g., 1200 cal)
      });

      test('handles very high calorie target', () {
        // Arrange
        const tdee = 4000.0;
        const goal = Goal.gain;

        // Act
        final target = CalorieTargetCalculator.calculate(
          tdee: tdee,
          goal: goal,
        );

        // Assert
        expect(target, 4500.0);
      });

      test('macros calculation handles zero calories gracefully', () {
        // Arrange
        const targetCalories = 0.0;

        // Act
        final macros = CalorieTargetCalculator.calculateMacros(
          targetCalories: targetCalories,
        );

        // Assert
        expect(macros['protein'], 0.0);
        expect(macros['carbs'], 0.0);
        expect(macros['fat'], 0.0);
      });
    });

    group('Real-world Scenarios', () {
      test('calculates calorie target for weight loss (sedentary office worker)', () {
        // Person with TDEE 1800, wants to lose weight
        const tdee = 1800.0;
        const goal = Goal.lose;

        final target = CalorieTargetCalculator.calculate(
          tdee: tdee,
          goal: goal,
        );

        expect(target, 1300.0);
        expect(target, lessThan(tdee));
      });

      test('calculates macros for muscle gain (active gym goer)', () {
        // Person wants to gain muscle, targeting 2800 calories
        const targetCalories = 2800.0;

        final macros = CalorieTargetCalculator.calculateMacros(
          targetCalories: targetCalories,
        );

        // Assert protein is substantial for muscle building
        expect(macros['protein'], 210.0); // Good for muscle building
        expect(macros['carbs'], 280.0); // Energy for workouts
        expect(macros['fat'], closeTo(93.33, 0.01)); // Hormone support
      });

      test('calculates maintenance calories for healthy adult', () {
        // TDEE 2200, wants to maintain weight
        const tdee = 2200.0;
        const goal = Goal.maintain;

        final target = CalorieTargetCalculator.calculate(
          tdee: tdee,
          goal: goal,
        );

        expect(target, 2200.0);
        expect(target, tdee);
      });
    });

    group('Integration with Goals', () {
      test('lose goal always produces calorie deficit', () {
        final tdeeValues = [1500.0, 2000.0, 2500.0, 3000.0];

        for (final tdee in tdeeValues) {
          final target = CalorieTargetCalculator.calculate(
            tdee: tdee,
            goal: Goal.lose,
          );

          expect(target, lessThan(tdee),
              reason: 'Lose goal should always create deficit for TDEE $tdee');
          expect(tdee - target, 500,
              reason: 'Deficit should be exactly 500 calories');
        }
      });

      test('gain goal always produces calorie surplus', () {
        final tdeeValues = [1500.0, 2000.0, 2500.0, 3000.0];

        for (final tdee in tdeeValues) {
          final target = CalorieTargetCalculator.calculate(
            tdee: tdee,
            goal: Goal.gain,
          );

          expect(target, greaterThan(tdee),
              reason: 'Gain goal should always create surplus for TDEE $tdee');
          expect(target - tdee, 500,
              reason: 'Surplus should be exactly 500 calories');
        }
      });

      test('maintain goal always equals TDEE', () {
        final tdeeValues = [1500.0, 2000.0, 2500.0, 3000.0];

        for (final tdee in tdeeValues) {
          final target = CalorieTargetCalculator.calculate(
            tdee: tdee,
            goal: Goal.maintain,
          );

          expect(target, tdee,
              reason: 'Maintain goal should equal TDEE');
        }
      });
    });
  });
}
