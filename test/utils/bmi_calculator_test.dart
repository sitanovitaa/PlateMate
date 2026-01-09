import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platemate/models/bmi_model.dart';
import 'package:platemate/utils/bmi_calculator.dart';

void main() {
  group('BMICalculator', () {
    group('BMI Formula Calculation', () {
      test('calculates BMI using correct formula: weight / (height in m)^2', () {
        // Arrange
        const weight = 70.0; // kg
        const height = 175.0; // cm
        
        // Expected: 70 / (1.75)^2 = 70 / 3.0625 = 22.857142857...
        const expectedBMI = 22.857142857142858;

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, closeTo(expectedBMI, 0.000001));
        expect(result.value, closeTo(22.86, 0.01));
      });

      test('calculates BMI for different weight and height', () {
        // Arrange
        const weight = 80.0; // kg
        const height = 180.0; // cm
        
        // Expected: 80 / (1.8)^2 = 80 / 3.24 = 24.691358...
        const expectedBMI = 24.691358024691358;

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, closeTo(expectedBMI, 0.000001));
      });
    });

    group('Underweight Category (BMI < 18.5)', () {
      test('classifies BMI 17.0 as Kekurangan Berat Badan with blue color', () {
        // Arrange
        const weight = 50.0;
        const height = 170.0;
        // BMI: 50 / (1.7)^2 = 17.301...

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, lessThan(18.5));
        expect(result.category, 'Kekurangan Berat Badan');
        expect(result.color, Colors.blue);
      });

      test('classifies BMI exactly 18.4 as underweight', () {
        // Arrange
        const weight = 48.0;
        const height = 161.0;
        // BMI: 48 / (1.61)^2 ≈ 18.51 (slightly above boundary)
        // Let's use weight that gives exactly under 18.5
        const weight2 = 47.8;
        const height2 = 161.0;
        // BMI: 47.8 / (1.61)^2 ≈ 18.43

        // Act
        final result = BMICalculator.calculate(weight: weight2, height: height2);

        // Assert
        expect(result.value, lessThan(18.5));
        expect(result.category, 'Kekurangan Berat Badan');
        expect(result.color, Colors.blue);
      });

      test('classifies very low BMI as underweight', () {
        // Arrange
        const weight = 40.0;
        const height = 170.0;
        // BMI: 40 / (1.7)^2 = 13.84...

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, lessThan(18.5));
        expect(result.value, closeTo(13.84, 0.01));
        expect(result.category, 'Kekurangan Berat Badan');
        expect(result.color, Colors.blue);
      });
    });

    group('Normal Weight Category (18.5 ≤ BMI < 25)', () {
      test('classifies BMI 22.0 as Normal with green color', () {
        // Arrange
        const weight = 70.0;
        const height = 178.0;
        // BMI: 70 / (1.78)^2 = 22.09...

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, greaterThanOrEqualTo(18.5));
        expect(result.value, lessThan(25));
        expect(result.category, 'Normal');
        expect(result.color, Colors.green);
      });

      test('classifies BMI exactly at 18.5 boundary as Normal', () {
        // Arrange
        const weight = 51.0;
        const height = 166.0;
        // BMI: 51 / (1.66)^2 = 18.51...

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, greaterThanOrEqualTo(18.5));
        expect(result.value, lessThan(25));
        expect(result.category, 'Normal');
        expect(result.color, Colors.green);
      });

      test('classifies BMI just below 25 as Normal', () {
        // Arrange
        const weight = 74.0;
        const height = 173.0;
        // BMI: 74 / (1.73)^2 = 24.73...

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, lessThan(25));
        expect(result.value, greaterThanOrEqualTo(18.5));
        expect(result.category, 'Normal');
        expect(result.color, Colors.green);
      });
    });

    group('Overweight Category (25 ≤ BMI < 30)', () {
      test('classifies BMI 27.0 as Kelebihan Berat Badan with orange color', () {
        // Arrange
        const weight = 85.0;
        const height = 175.0;
        // BMI: 85 / (1.75)^2 = 27.755...

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, greaterThanOrEqualTo(25));
        expect(result.value, lessThan(30));
        expect(result.category, 'Kelebihan Berat Badan');
        expect(result.color, Colors.orange);
      });

      test('classifies BMI exactly at 25 boundary as Overweight', () {
        // Arrange
        const weight = 76.5;
        const height = 175.0;
        // BMI: 76.5 / (1.75)^2 = 24.979...
        const weight2 = 76.6;
        // BMI: 76.6 / (1.75)^2 = 25.012...

        // Act
        final result = BMICalculator.calculate(weight: weight2, height: height);

        // Assert
        expect(result.value, greaterThanOrEqualTo(25));
        expect(result.value, lessThan(30));
        expect(result.category, 'Kelebihan Berat Badan');
        expect(result.color, Colors.orange);
      });

      test('classifies BMI just below 30 as Overweight', () {
        // Arrange
        const weight = 91.5;
        const height = 175.0;
        // BMI: 91.5 / (1.75)^2 = 29.877...

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, lessThan(30));
        expect(result.value, greaterThanOrEqualTo(25));
        expect(result.category, 'Kelebihan Berat Badan');
        expect(result.color, Colors.orange);
      });
    });

    group('Obese Category (BMI ≥ 30)', () {
      test('classifies BMI 32.0 as Obesitas with red color', () {
        // Arrange
        const weight = 95.0;
        const height = 172.0;
        // BMI: 95 / (1.72)^2 = 32.11...

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, greaterThanOrEqualTo(30));
        expect(result.category, 'Obesitas');
        expect(result.color, Colors.red);
      });

      test('classifies BMI exactly at 30 boundary as Obese', () {
        // Arrange
        const weight = 91.9;
        const height = 175.0;
        // BMI: 91.9 / (1.75)^2 = 30.008...

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, greaterThanOrEqualTo(30));
        expect(result.category, 'Obesitas');
        expect(result.color, Colors.red);
      });

      test('classifies very high BMI as Obese', () {
        // Arrange
        const weight = 120.0;
        const height = 170.0;
        // BMI: 120 / (1.7)^2 = 41.52...

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, greaterThanOrEqualTo(30));
        expect(result.value, closeTo(41.52, 0.01));
        expect(result.category, 'Obesitas');
        expect(result.color, Colors.red);
      });
    });

    group('Edge Cases and Boundary Testing', () {
      test('handles very short height', () {
        // Arrange
        const weight = 50.0;
        const height = 140.0; // 1.4m
        // BMI: 50 / (1.4)^2 = 25.51...

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, closeTo(25.51, 0.01));
        expect(result.category, 'Kelebihan Berat Badan');
      });

      test('handles very tall height', () {
        // Arrange
        const weight = 90.0;
        const height = 200.0; // 2.0m
        // BMI: 90 / (2.0)^2 = 22.5

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, 22.5);
        expect(result.category, 'Normal');
      });

      test('handles decimal values', () {
        // Arrange
        const weight = 68.5;
        const height = 172.5;
        // BMI: 68.5 / (1.725)^2 = 23.02...

        // Act
        final result = BMICalculator.calculate(weight: weight, height: height);

        // Assert
        expect(result.value, closeTo(23.02, 0.01));
        expect(result.category, 'Normal');
        expect(result.color, Colors.green);
      });

      test('same BMI value with different weight-height combinations', () {
        // Arrange - both should give approximately same BMI
        const weight1 = 70.0;
        const height1 = 175.0;
        
        const weight2 = 80.0;
        const height2 = 186.9; // Adjusted to give similar BMI

        // Act
        final result1 = BMICalculator.calculate(weight: weight1, height: height1);
        final result2 = BMICalculator.calculate(weight: weight2, height: height2);

        // Assert - BMIs should be close
        expect(result1.value, closeTo(result2.value, 0.05));
      });
    });

    group('BMI Category Boundaries', () {
      test('verifies exact boundary values between categories', () {
        // Test lower boundaries
        const height = 175.0;
        
        // Underweight/Normal boundary at BMI 18.5
        // weight = BMI × (height)^2 = 18.5 × 1.75^2 = 56.65625
        final underweightMax = BMICalculator.calculate(
          weight: 56.6,
          height: height,
        );
        expect(underweightMax.category, 'Kekurangan Berat Badan');
        
        final normalMin = BMICalculator.calculate(
          weight: 56.7,
          height: height,
        );
        expect(normalMin.category, 'Normal');

        // Normal/Overweight boundary at BMI 25
        // weight = 25 × 1.75^2 = 76.5625
        final normalMax = BMICalculator.calculate(
          weight: 76.5,
          height: height,
        );
        expect(normalMax.category, 'Normal');
        
        final overweightMin = BMICalculator.calculate(
          weight: 76.7,
          height: height,
        );
        expect(overweightMin.category, 'Kelebihan Berat Badan');

        // Overweight/Obese boundary at BMI 30
        // weight = 30 × 1.75^2 = 91.875
        final overweightMax = BMICalculator.calculate(
          weight: 91.8,
          height: height,
        );
        expect(overweightMax.category, 'Kelebihan Berat Badan');
        
        final obeseMin = BMICalculator.calculate(
          weight: 92.0,
          height: height,
        );
        expect(obeseMin.category, 'Obesitas');
      });
    });

    group('BMIResult Model', () {
      test('BMIResult contains all required fields', () {
        // Act
        final result = BMICalculator.calculate(weight: 70.0, height: 175.0);

        // Assert
        expect(result.value, isA<double>());
        expect(result.category, isA<String>());
        expect(result.color, isA<Color>());
        expect(result.value, greaterThan(0));
        expect(result.category, isNotEmpty);
      });
    });

    group('Real-world Examples', () {
      test('calculates BMI for typical adult male', () {
        // Average adult male: 70kg, 175cm
        final result = BMICalculator.calculate(weight: 70.0, height: 175.0);

        expect(result.value, closeTo(22.86, 0.01));
        expect(result.category, 'Normal');
        expect(result.color, Colors.green);
      });

      test('calculates BMI for typical adult female', () {
        // Average adult female: 60kg, 165cm
        final result = BMICalculator.calculate(weight: 60.0, height: 165.0);

        expect(result.value, closeTo(22.04, 0.01));
        expect(result.category, 'Normal');
        expect(result.color, Colors.green);
      });

      test('calculates BMI for athlete with high muscle mass', () {
        // Athletic build: 85kg, 180cm
        final result = BMICalculator.calculate(weight: 85.0, height: 180.0);

        expect(result.value, closeTo(26.23, 0.01));
        expect(result.category, 'Kelebihan Berat Badan');
        expect(result.color, Colors.orange);
        // Note: BMI doesn't account for muscle mass, so athletes may be classified as overweight
      });
    });
  });
}
