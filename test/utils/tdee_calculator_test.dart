import 'package:flutter_test/flutter_test.dart';
import 'package:platemate/models/enums/activity_level_enum.dart';
import 'package:platemate/utils/tdee_calculator.dart';

void main() {
  group('TDEECalculator', () {
    const baseBMR = 1500.0;

    group('Activity Level Multipliers', () {
      test('calculates TDEE for sedentary activity level (1.2)', () {
        // Arrange
        const activityLevel = ActivityLevel.sedentary;
        const expectedTDEE = 1500.0 * 1.2; // 1800.0

        // Act
        final tdee = TDEECalculator.calculate(
          bmr: baseBMR,
          activityLevel: activityLevel,
        );

        // Assert
        expect(tdee, expectedTDEE);
        expect(tdee, 1800.0);
      });

      test('calculates TDEE for light activity level (1.375)', () {
        // Arrange
        const activityLevel = ActivityLevel.light;
        const expectedTDEE = 1500.0 * 1.375; // 2062.5

        // Act
        final tdee = TDEECalculator.calculate(
          bmr: baseBMR,
          activityLevel: activityLevel,
        );

        // Assert
        expect(tdee, expectedTDEE);
        expect(tdee, 2062.5);
      });

      test('calculates TDEE for moderate activity level (1.55)', () {
        // Arrange
        const activityLevel = ActivityLevel.moderate;
        const expectedTDEE = 1500.0 * 1.55; // 2325.0

        // Act
        final tdee = TDEECalculator.calculate(
          bmr: baseBMR,
          activityLevel: activityLevel,
        );

        // Assert
        expect(tdee, expectedTDEE);
        expect(tdee, 2325.0);
      });

      test('calculates TDEE for active activity level (1.725)', () {
        // Arrange
        const activityLevel = ActivityLevel.active;
        const expectedTDEE = 1500.0 * 1.725; // 2587.5

        // Act
        final tdee = TDEECalculator.calculate(
          bmr: baseBMR,
          activityLevel: activityLevel,
        );

        // Assert
        expect(tdee, expectedTDEE);
        expect(tdee, 2587.5);
      });

      test('calculates TDEE for very active activity level (1.9)', () {
        // Arrange
        const activityLevel = ActivityLevel.veryActive;
        const expectedTDEE = 1500.0 * 1.9; // 2850.0

        // Act
        final tdee = TDEECalculator.calculate(
          bmr: baseBMR,
          activityLevel: activityLevel,
        );

        // Assert
        expect(tdee, expectedTDEE);
        expect(tdee, 2850.0);
      });
    });

    group('Different BMR Values', () {
      test('calculates TDEE for low BMR with sedentary activity', () {
        // Arrange
        const bmr = 1200.0;
        const activityLevel = ActivityLevel.sedentary;
        const expectedTDEE = 1200.0 * 1.2; // 1440.0

        // Act
        final tdee = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: activityLevel,
        );

        // Assert
        expect(tdee, expectedTDEE);
      });

      test('calculates TDEE for high BMR with very active activity', () {
        // Arrange
        const bmr = 2000.0;
        const activityLevel = ActivityLevel.veryActive;
        const expectedTDEE = 2000.0 * 1.9; // 3800.0

        // Act
        final tdee = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: activityLevel,
        );

        // Assert
        expect(tdee, expectedTDEE);
      });

      test('calculates TDEE for average BMR with moderate activity', () {
        // Arrange
        const bmr = 1673.75;
        const activityLevel = ActivityLevel.moderate;
        const expectedTDEE = 1673.75 * 1.55; // 2594.3125

        // Act
        final tdee = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: activityLevel,
        );

        // Assert
        expect(tdee, expectedTDEE);
        expect(tdee, closeTo(2594.31, 0.01));
      });
    });

    group('Activity Level Comparisons', () {
      test('TDEE increases with activity level for same BMR', () {
        // Arrange
        const bmr = 1600.0;

        // Act
        final sedentaryTDEE = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: ActivityLevel.sedentary,
        );

        final lightTDEE = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: ActivityLevel.light,
        );

        final moderateTDEE = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: ActivityLevel.moderate,
        );

        final activeTDEE = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: ActivityLevel.active,
        );

        final veryActiveTDEE = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: ActivityLevel.veryActive,
        );

        // Assert
        expect(sedentaryTDEE, lessThan(lightTDEE));
        expect(lightTDEE, lessThan(moderateTDEE));
        expect(moderateTDEE, lessThan(activeTDEE));
        expect(activeTDEE, lessThan(veryActiveTDEE));
      });

      test('TDEE difference between sedentary and very active is significant', () {
        // Arrange
        const bmr = 1500.0;

        // Act
        final sedentaryTDEE = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: ActivityLevel.sedentary,
        );

        final veryActiveTDEE = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: ActivityLevel.veryActive,
        );

        // Assert
        // Difference: 1500 * 1.9 - 1500 * 1.2 = 2850 - 1800 = 1050
        final difference = veryActiveTDEE - sedentaryTDEE;
        expect(difference, 1050.0);
        expect(veryActiveTDEE / sedentaryTDEE, closeTo(1.583, 0.001));
      });
    });

    group('Edge Cases', () {
      test('handles decimal BMR values', () {
        // Arrange
        const bmr = 1628.125;
        const activityLevel = ActivityLevel.light;
        const expectedTDEE = 1628.125 * 1.375; // 2238.671875

        // Act
        final tdee = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: activityLevel,
        );

        // Assert
        expect(tdee, expectedTDEE);
        expect(tdee, closeTo(2238.67, 0.01));
      });

      test('handles very low BMR', () {
        // Arrange
        const bmr = 1000.0;
        const activityLevel = ActivityLevel.sedentary;
        const expectedTDEE = 1000.0 * 1.2; // 1200.0

        // Act
        final tdee = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: activityLevel,
        );

        // Assert
        expect(tdee, expectedTDEE);
        expect(tdee, greaterThan(bmr));
      });

      test('handles very high BMR', () {
        // Arrange
        const bmr = 2500.0;
        const activityLevel = ActivityLevel.veryActive;
        const expectedTDEE = 2500.0 * 1.9; // 4750.0

        // Act
        final tdee = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: activityLevel,
        );

        // Assert
        expect(tdee, expectedTDEE);
        expect(tdee, greaterThan(bmr));
      });

      test('TDEE is always greater than BMR', () {
        // Arrange - all multipliers are > 1.0
        const bmr = 1500.0;

        // Act & Assert for all activity levels
        for (final activityLevel in ActivityLevel.values) {
          final tdee = TDEECalculator.calculate(
            bmr: bmr,
            activityLevel: activityLevel,
          );
          
          expect(tdee, greaterThan(bmr),
              reason: 'TDEE should be greater than BMR for ${activityLevel.name}');
        }
      });

      test('verifies all multipliers are correct', () {
        // Verify the multiplier values are as expected
        expect(ActivityLevel.sedentary.multiplier, 1.2);
        expect(ActivityLevel.light.multiplier, 1.375);
        expect(ActivityLevel.moderate.multiplier, 1.55);
        expect(ActivityLevel.active.multiplier, 1.725);
        expect(ActivityLevel.veryActive.multiplier, 1.9);
      });
    });

    group('Real-world Scenarios', () {
      test('calculates TDEE for office worker (sedentary)', () {
        // Typical office worker BMR
        const bmr = 1650.0;
        const activityLevel = ActivityLevel.sedentary;

        // Act
        final tdee = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: activityLevel,
        );

        // Assert
        expect(tdee, 1980.0);
      });

      test('calculates TDEE for gym enthusiast (active)', () {
        // Someone who goes to gym 6-7 times/week
        const bmr = 1700.0;
        const activityLevel = ActivityLevel.active;

        // Act
        final tdee = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: activityLevel,
        );

        // Assert
        expect(tdee, 2932.5);
      });

      test('calculates TDEE for professional athlete (very active)', () {
        // Professional athlete with intense daily training
        const bmr = 1900.0;
        const activityLevel = ActivityLevel.veryActive;

        // Act
        final tdee = TDEECalculator.calculate(
          bmr: bmr,
          activityLevel: activityLevel,
        );

        // Assert
        expect(tdee, 3610.0);
      });
    });
  });
}
