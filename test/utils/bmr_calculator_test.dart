import 'package:flutter_test/flutter_test.dart';
import 'package:platemate/models/enums/gender_enum.dart';
import 'package:platemate/utils/bmr_calculator.dart';

void main() {
  group('BMRCalculator', () {
    group('Male BMR Calculation', () {
      test('calculates BMR correctly for male using Mifflin-St Jeor formula', () {
        // Arrange
        const weight = 70.0; // kg
        const height = 175.0; // cm
        const age = 25;
        const gender = Gender.male;

        // Expected: (10 × 70) + (6.25 × 175) − (5 × 25) + 5
        // = 700 + 1093.75 - 125 + 5 = 1673.75
        const expectedBMR = 1673.75;

        // Act
        final bmr = BMRCalculator.calculate(
          weight: weight,
          height: height,
          age: age,
          gender: gender,
        );

        // Assert
        expect(bmr, expectedBMR);
      });

      test('calculates BMR for younger male', () {
        // Arrange
        const weight = 60.0;
        const height = 170.0;
        const age = 18;
        const gender = Gender.male;

        // Expected: (10 × 60) + (6.25 × 170) − (5 × 18) + 5
        // = 600 + 1062.5 - 90 + 5 = 1577.5
        const expectedBMR = 1577.5;

        // Act
        final bmr = BMRCalculator.calculate(
          weight: weight,
          height: height,
          age: age,
          gender: gender,
        );

        // Assert
        expect(bmr, expectedBMR);
      });

      test('calculates BMR for older male with higher weight', () {
        // Arrange
        const weight = 90.0;
        const height = 180.0;
        const age = 50;
        const gender = Gender.male;

        // Expected: (10 × 90) + (6.25 × 180) − (5 × 50) + 5
        // = 900 + 1125 - 250 + 5 = 1780
        const expectedBMR = 1780.0;

        // Act
        final bmr = BMRCalculator.calculate(
          weight: weight,
          height: height,
          age: age,
          gender: gender,
        );

        // Assert
        expect(bmr, expectedBMR);
      });
    });

    group('Female BMR Calculation', () {
      test('calculates BMR correctly for female using Mifflin-St Jeor formula', () {
        // Arrange
        const weight = 60.0; // kg
        const height = 165.0; // cm
        const age = 25;
        const gender = Gender.female;

        // Expected: (10 × 60) + (6.25 × 165) − (5 × 25) − 161
        // = 600 + 1031.25 - 125 - 161 = 1345.25
        const expectedBMR = 1345.25;

        // Act
        final bmr = BMRCalculator.calculate(
          weight: weight,
          height: height,
          age: age,
          gender: gender,
        );

        // Assert
        expect(bmr, expectedBMR);
      });

      test('calculates BMR for younger female', () {
        // Arrange
        const weight = 50.0;
        const height = 160.0;
        const age = 20;
        const gender = Gender.female;

        // Expected: (10 × 50) + (6.25 × 160) − (5 × 20) − 161
        // = 500 + 1000 - 100 - 161 = 1239
        const expectedBMR = 1239.0;

        // Act
        final bmr = BMRCalculator.calculate(
          weight: weight,
          height: height,
          age: age,
          gender: gender,
        );

        // Assert
        expect(bmr, expectedBMR);
      });

      test('calculates BMR for older female with higher weight', () {
        // Arrange
        const weight = 75.0;
        const height = 170.0;
        const age = 45;
        const gender = Gender.female;

        // Expected: (10 × 75) + (6.25 × 170) − (5 × 45) − 161
        // = 750 + 1062.5 - 225 - 161 = 1426.5
        const expectedBMR = 1426.5;

        // Act
        final bmr = BMRCalculator.calculate(
          weight: weight,
          height: height,
          age: age,
          gender: gender,
        );

        // Assert
        expect(bmr, expectedBMR);
      });
    });

    group('Edge Cases', () {
      test('handles minimum realistic values', () {
        // Arrange - very small person
        const weight = 40.0;
        const height = 140.0;
        const age = 18;
        const gender = Gender.female;

        // Expected: (10 × 40) + (6.25 × 140) − (5 × 18) − 161
        // = 400 + 875 - 90 - 161 = 1024
        const expectedBMR = 1024.0;

        // Act
        final bmr = BMRCalculator.calculate(
          weight: weight,
          height: height,
          age: age,
          gender: gender,
        );

        // Assert
        expect(bmr, expectedBMR);
        expect(bmr, greaterThan(0));
      });

      test('handles maximum realistic values', () {
        // Arrange - very large person
        const weight = 150.0;
        const height = 200.0;
        const age = 70;
        const gender = Gender.male;

        // Expected: (10 × 150) + (6.25 × 200) − (5 × 70) + 5
        // = 1500 + 1250 - 350 + 5 = 2405
        const expectedBMR = 2405.0;

        // Act
        final bmr = BMRCalculator.calculate(
          weight: weight,
          height: height,
          age: age,
          gender: gender,
        );

        // Assert
        expect(bmr, expectedBMR);
      });

      test('male BMR is always higher than female for same stats', () {
        // Arrange
        const weight = 70.0;
        const height = 170.0;
        const age = 30;

        // Act
        final maleBMR = BMRCalculator.calculate(
          weight: weight,
          height: height,
          age: age,
          gender: Gender.male,
        );

        final femaleBMR = BMRCalculator.calculate(
          weight: weight,
          height: height,
          age: age,
          gender: Gender.female,
        );

        // Assert
        // Male formula adds +5, female adds -161, difference = 166
        expect(maleBMR - femaleBMR, 166);
        expect(maleBMR, greaterThan(femaleBMR));
      });

      test('BMR decreases with age for same weight and height', () {
        // Arrange
        const weight = 70.0;
        const height = 175.0;
        const gender = Gender.male;

        // Act
        final youngBMR = BMRCalculator.calculate(
          weight: weight,
          height: height,
          age: 25,
          gender: gender,
        );

        final oldBMR = BMRCalculator.calculate(
          weight: weight,
          height: height,
          age: 55,
          gender: gender,
        );

        // Assert
        // Age difference is 30 years, BMR should decrease by 5 × 30 = 150
        expect(youngBMR - oldBMR, 150);
        expect(youngBMR, greaterThan(oldBMR));
      });

      test('handles decimal values correctly', () {
        // Arrange
        const weight = 68.5;
        const height = 172.5;
        const age = 28;
        const gender = Gender.male;

        // Expected: (10 × 68.5) + (6.25 × 172.5) − (5 × 28) + 5
        // = 685 + 1078.125 - 140 + 5 = 1628.125
        const expectedBMR = 1628.125;

        // Act
        final bmr = BMRCalculator.calculate(
          weight: weight,
          height: height,
          age: age,
          gender: gender,
        );

        // Assert
        expect(bmr, expectedBMR);
      });
    });
  });
}
