import 'package:flutter_test/flutter_test.dart';
import 'package:platemate/models/enums/activity_level_enum.dart';
import 'package:platemate/models/enums/gender_enum.dart';
import 'package:platemate/models/enums/goal_enum.dart';
import 'package:platemate/models/user_model.dart';

void main() {
  group('UserProfile Model', () {
    final testDate = DateTime(2024, 1, 1, 12, 0, 0);

    group('Constructor', () {
      test('creates UserProfile instance with all required fields', () {
        // Arrange & Act
        final profile = UserProfile(
          id: 'user_123',
          name: 'John Doe',
          gender: Gender.male,
          age: 25,
          weight: 70.0,
          height: 175.0,
          activityLevel: ActivityLevel.moderate,
          goal: Goal.maintain,
          bmr: 1673.75,
          tdee: 2594.31,
          targetCalories: 2594,
          createdAt: testDate,
          updatedAt: testDate,
        );

        // Assert
        expect(profile.id, 'user_123');
        expect(profile.name, 'John Doe');
        expect(profile.gender, Gender.male);
        expect(profile.age, 25);
        expect(profile.weight, 70.0);
        expect(profile.height, 175.0);
        expect(profile.activityLevel, ActivityLevel.moderate);
        expect(profile.goal, Goal.maintain);
        expect(profile.bmr, 1673.75);
        expect(profile.tdee, 2594.31);
        expect(profile.targetCalories, 2594);
        expect(profile.createdAt, testDate);
        expect(profile.updatedAt, testDate);
      });

      test('creates UserProfile with female gender and different goal', () {
        // Arrange & Act
        final profile = UserProfile(
          id: 'user_456',
          name: 'Jane Smith',
          gender: Gender.female,
          age: 30,
          weight: 60.0,
          height: 165.0,
          activityLevel: ActivityLevel.light,
          goal: Goal.lose,
          bmr: 1345.25,
          tdee: 1849.72,
          targetCalories: 1350,
          createdAt: testDate,
          updatedAt: testDate,
        );

        // Assert
        expect(profile.gender, Gender.female);
        expect(profile.goal, Goal.lose);
        expect(profile.targetCalories, lessThan(profile.tdee.round()));
      });
    });

    group('fromJson', () {
      test('creates UserProfile from JSON with all fields', () {
        // Arrange
        final json = {
          'id': 'user_789',
          'name': 'Alice Johnson',
          'gender': 'female',
          'age': 28,
          'weight': 65.5,
          'height': 168.0,
          'activity_level': 'moderate',
          'goal': 'lose',
          'bmr': 1450.5,
          'tdee': 2248.275,
          'target_calories': 1748,
          'created_at': '2024-01-01T12:00:00.000Z',
          'updated_at': '2024-01-15T10:30:00.000Z',
        };

        // Act
        final profile = UserProfile.fromJson(json);

        // Assert
        expect(profile.id, 'user_789');
        expect(profile.name, 'Alice Johnson');
        expect(profile.gender, Gender.female);
        expect(profile.age, 28);
        expect(profile.weight, 65.5);
        expect(profile.height, 168.0);
        expect(profile.activityLevel, ActivityLevel.moderate);
        expect(profile.goal, Goal.lose);
        expect(profile.bmr, 1450.5);
        expect(profile.tdee, 2248.275);
        expect(profile.targetCalories, 1748);
        expect(profile.createdAt.year, 2024);
        expect(profile.createdAt.month, 1);
        expect(profile.createdAt.day, 1);
        expect(profile.updatedAt.month, 1);
        expect(profile.updatedAt.day, 15);
      });

      test('creates UserProfile from JSON with male gender', () {
        // Arrange
        final json = {
          'id': 'user_101',
          'name': 'Bob Williams',
          'gender': 'male',
          'age': 35,
          'weight': 80.0,
          'height': 180.0,
          'activity_level': 'active',
          'goal': 'gain',
          'bmr': 1780.0,
          'tdee': 3070.5,
          'target_calories': 3570,
          'created_at': '2024-02-01T08:00:00.000Z',
          'updated_at': '2024-02-01T08:00:00.000Z',
        };

        // Act
        final profile = UserProfile.fromJson(json);

        // Assert
        expect(profile.gender, Gender.male);
        expect(profile.activityLevel, ActivityLevel.active);
        expect(profile.goal, Goal.gain);
      });

      test('handles different activity levels from JSON', () {
        // Test all activity levels
        final activityLevels = {
          'sedentary': ActivityLevel.sedentary,
          'light': ActivityLevel.light,
          'moderate': ActivityLevel.moderate,
          'active': ActivityLevel.active,
          'veryActive': ActivityLevel.veryActive,
        };

        for (final entry in activityLevels.entries) {
          final json = {
            'id': 'user_test',
            'name': 'Test User',
            'gender': 'male',
            'age': 25,
            'weight': 70.0,
            'height': 175.0,
            'activity_level': entry.key,
            'goal': 'maintain',
            'bmr': 1673.75,
            'tdee': 2000.0,
            'target_calories': 2000,
            'created_at': '2024-01-01T00:00:00.000Z',
            'updated_at': '2024-01-01T00:00:00.000Z',
          };

          final profile = UserProfile.fromJson(json);
          expect(profile.activityLevel, entry.value);
        }
      });

      test('handles different goals from JSON', () {
        // Test all goals
        final goals = {
          'lose': Goal.lose,
          'maintain': Goal.maintain,
          'gain': Goal.gain,
        };

        for (final entry in goals.entries) {
          final json = {
            'id': 'user_test',
            'name': 'Test User',
            'gender': 'female',
            'age': 30,
            'weight': 60.0,
            'height': 165.0,
            'activity_level': 'moderate',
            'goal': entry.key,
            'bmr': 1345.25,
            'tdee': 2085.14,
            'target_calories': 2000,
            'created_at': '2024-01-01T00:00:00.000Z',
            'updated_at': '2024-01-01T00:00:00.000Z',
          };

          final profile = UserProfile.fromJson(json);
          expect(profile.goal, entry.value);
        }
      });

      test('handles integer values from JSON (converts to double)', () {
        // Arrange - JSON might have integers
        final json = {
          'id': 'user_102',
          'name': 'Charlie Brown',
          'gender': 'male',
          'age': 40,
          'weight': 75, // int
          'height': 178, // int
          'activity_level': 'light',
          'goal': 'maintain',
          'bmr': 1700, // int
          'tdee': 2338, // int
          'target_calories': 2338,
          'created_at': '2024-01-01T00:00:00.000Z',
          'updated_at': '2024-01-01T00:00:00.000Z',
        };

        // Act
        final profile = UserProfile.fromJson(json);

        // Assert
        expect(profile.weight, 75.0);
        expect(profile.height, 178.0);
        expect(profile.bmr, 1700.0);
        expect(profile.tdee, 2338.0);
      });
    });

    group('toJson', () {
      test('converts UserProfile to JSON with all fields', () {
        // Arrange
        final profile = UserProfile(
          id: 'user_202',
          name: 'Diana Prince',
          gender: Gender.female,
          age: 27,
          weight: 58.5,
          height: 170.0,
          activityLevel: ActivityLevel.active,
          goal: Goal.maintain,
          bmr: 1380.0,
          tdee: 2380.5,
          targetCalories: 2380,
          createdAt: DateTime.parse('2024-03-01T09:00:00.000Z'),
          updatedAt: DateTime.parse('2024-03-10T14:30:00.000Z'),
        );

        // Act
        final json = profile.toJson();

        // Assert
        expect(json['id'], 'user_202');
        expect(json['name'], 'Diana Prince');
        expect(json['gender'], 'female');
        expect(json['age'], 27);
        expect(json['weight'], 58.5);
        expect(json['height'], 170.0);
        expect(json['activity_level'], 'active');
        expect(json['goal'], 'maintain');
        expect(json['bmr'], 1380.0);
        expect(json['tdee'], 2380.5);
        expect(json['target_calories'], 2380);
        expect(json['created_at'], '2024-03-01T09:00:00.000Z');
        expect(json['updated_at'], '2024-03-10T14:30:00.000Z');
      });

      test('JSON round-trip preserves data', () {
        // Arrange
        final original = UserProfile(
          id: 'user_303',
          name: 'Eve Anderson',
          gender: Gender.female,
          age: 32,
          weight: 62.0,
          height: 166.5,
          activityLevel: ActivityLevel.moderate,
          goal: Goal.lose,
          bmr: 1390.5,
          tdee: 2155.275,
          targetCalories: 1655,
          createdAt: DateTime.parse('2024-04-01T10:00:00.000Z'),
          updatedAt: DateTime.parse('2024-04-05T16:45:00.000Z'),
        );

        // Act
        final json = original.toJson();
        final reconstructed = UserProfile.fromJson(json);

        // Assert
        expect(reconstructed, original);
        expect(reconstructed.id, original.id);
        expect(reconstructed.name, original.name);
        expect(reconstructed.gender, original.gender);
        expect(reconstructed.age, original.age);
        expect(reconstructed.weight, original.weight);
        expect(reconstructed.height, original.height);
        expect(reconstructed.activityLevel, original.activityLevel);
        expect(reconstructed.goal, original.goal);
        expect(reconstructed.bmr, original.bmr);
        expect(reconstructed.tdee, original.tdee);
        expect(reconstructed.targetCalories, original.targetCalories);
        expect(reconstructed.createdAt, original.createdAt);
        expect(reconstructed.updatedAt, original.updatedAt);
      });
    });

    group('copyWith', () {
      test('creates copy with updated single field', () {
        // Arrange
        final profile = UserProfile(
          id: 'user_404',
          name: 'Frank Miller',
          gender: Gender.male,
          age: 29,
          weight: 85.0,
          height: 182.0,
          activityLevel: ActivityLevel.sedentary,
          goal: Goal.lose,
          bmr: 1900.0,
          tdee: 2280.0,
          targetCalories: 1780,
          createdAt: testDate,
          updatedAt: testDate,
        );

        // Act
        final updated = profile.copyWith(weight: 83.0);

        // Assert
        expect(updated.id, profile.id);
        expect(updated.name, profile.name);
        expect(updated.gender, profile.gender);
        expect(updated.age, profile.age);
        expect(updated.weight, 83.0); // Changed
        expect(updated.height, profile.height);
        expect(updated.activityLevel, profile.activityLevel);
        expect(updated.goal, profile.goal);
      });

      test('creates copy with multiple updated fields', () {
        // Arrange
        final profile = UserProfile(
          id: 'user_505',
          name: 'Grace Lee',
          gender: Gender.female,
          age: 26,
          weight: 55.0,
          height: 162.0,
          activityLevel: ActivityLevel.light,
          goal: Goal.maintain,
          bmr: 1280.0,
          tdee: 1760.0,
          targetCalories: 1760,
          createdAt: testDate,
          updatedAt: testDate,
        );

        // Act
        final updated = profile.copyWith(
          activityLevel: ActivityLevel.moderate,
          tdee: 1984.0,
          targetCalories: 1984,
          updatedAt: DateTime(2024, 1, 15),
        );

        // Assert
        expect(updated.activityLevel, ActivityLevel.moderate);
        expect(updated.tdee, 1984.0);
        expect(updated.targetCalories, 1984);
        expect(updated.updatedAt, DateTime(2024, 1, 15));
        // Other fields unchanged
        expect(updated.id, profile.id);
        expect(updated.weight, profile.weight);
        expect(updated.bmr, profile.bmr);
      });

      test('creates copy with updated goal', () {
        // Arrange
        final profile = UserProfile(
          id: 'user_606',
          name: 'Henry Wilson',
          gender: Gender.male,
          age: 33,
          weight: 78.0,
          height: 177.0,
          activityLevel: ActivityLevel.moderate,
          goal: Goal.maintain,
          bmr: 1750.0,
          tdee: 2712.5,
          targetCalories: 2712,
          createdAt: testDate,
          updatedAt: testDate,
        );

        // Act - User changes goal to gain weight
        final updated = profile.copyWith(
          goal: Goal.gain,
          targetCalories: 3212, // TDEE + 500
          updatedAt: DateTime.now(),
        );

        // Assert
        expect(updated.goal, Goal.gain);
        expect(updated.targetCalories, 3212);
        expect(updated.targetCalories, greaterThan(profile.targetCalories));
      });

      test('creates copy with no changes when no parameters provided', () {
        // Arrange
        final profile = UserProfile(
          id: 'user_707',
          name: 'Iris Taylor',
          gender: Gender.female,
          age: 31,
          weight: 63.0,
          height: 169.0,
          activityLevel: ActivityLevel.active,
          goal: Goal.lose,
          bmr: 1410.0,
          tdee: 2432.25,
          targetCalories: 1932,
          createdAt: testDate,
          updatedAt: testDate,
        );

        // Act
        final copy = profile.copyWith();

        // Assert
        expect(copy, profile);
      });

      test('creates copy with updated calculated values (BMR, TDEE)', () {
        // Arrange
        final profile = UserProfile(
          id: 'user_808',
          name: 'Jack Davis',
          gender: Gender.male,
          age: 28,
          weight: 72.0,
          height: 176.0,
          activityLevel: ActivityLevel.light,
          goal: Goal.maintain,
          bmr: 1700.0,
          tdee: 2337.5,
          targetCalories: 2337,
          createdAt: testDate,
          updatedAt: testDate,
        );

        // Act - User updated weight, so BMR and TDEE need recalculation
        final updated = profile.copyWith(
          weight: 70.0,
          bmr: 1670.0, // Recalculated
          tdee: 2296.25, // Recalculated
          targetCalories: 2296,
          updatedAt: DateTime.now(),
        );

        // Assert
        expect(updated.weight, 70.0);
        expect(updated.bmr, 1670.0);
        expect(updated.tdee, 2296.25);
        expect(updated.targetCalories, 2296);
      });
    });

    group('Equality', () {
      test('two UserProfile instances with same values are equal', () {
        // Arrange
        final profile1 = UserProfile(
          id: 'user_900',
          name: 'Karen White',
          gender: Gender.female,
          age: 29,
          weight: 59.0,
          height: 164.0,
          activityLevel: ActivityLevel.moderate,
          goal: Goal.maintain,
          bmr: 1350.0,
          tdee: 2092.5,
          targetCalories: 2092,
          createdAt: testDate,
          updatedAt: testDate,
        );

        final profile2 = UserProfile(
          id: 'user_900',
          name: 'Karen White',
          gender: Gender.female,
          age: 29,
          weight: 59.0,
          height: 164.0,
          activityLevel: ActivityLevel.moderate,
          goal: Goal.maintain,
          bmr: 1350.0,
          tdee: 2092.5,
          targetCalories: 2092,
          createdAt: testDate,
          updatedAt: testDate,
        );

        // Assert
        expect(profile1, profile2);
        expect(profile1 == profile2, true);
      });

      test('two UserProfile instances with different values are not equal', () {
        // Arrange
        final profile1 = UserProfile(
          id: 'user_901',
          name: 'User One',
          gender: Gender.male,
          age: 25,
          weight: 70.0,
          height: 175.0,
          activityLevel: ActivityLevel.moderate,
          goal: Goal.maintain,
          bmr: 1673.75,
          tdee: 2594.31,
          targetCalories: 2594,
          createdAt: testDate,
          updatedAt: testDate,
        );

        final profile2 = UserProfile(
          id: 'user_902',
          name: 'User Two',
          gender: Gender.female,
          age: 30,
          weight: 60.0,
          height: 165.0,
          activityLevel: ActivityLevel.light,
          goal: Goal.lose,
          bmr: 1345.25,
          tdee: 1849.72,
          targetCalories: 1350,
          createdAt: testDate,
          updatedAt: testDate,
        );

        // Assert
        expect(profile1, isNot(profile2));
        expect(profile1 == profile2, false);
      });

      test('hashCode is consistent with equality', () {
        // Arrange
        final profile1 = UserProfile(
          id: 'user_1000',
          name: 'Test User',
          gender: Gender.male,
          age: 30,
          weight: 75.0,
          height: 180.0,
          activityLevel: ActivityLevel.active,
          goal: Goal.gain,
          bmr: 1750.0,
          tdee: 3018.75,
          targetCalories: 3518,
          createdAt: testDate,
          updatedAt: testDate,
        );

        final profile2 = UserProfile(
          id: 'user_1000',
          name: 'Test User',
          gender: Gender.male,
          age: 30,
          weight: 75.0,
          height: 180.0,
          activityLevel: ActivityLevel.active,
          goal: Goal.gain,
          bmr: 1750.0,
          tdee: 3018.75,
          targetCalories: 3518,
          createdAt: testDate,
          updatedAt: testDate,
        );

        // Assert
        expect(profile1.hashCode, profile2.hashCode);
      });
    });

    group('Real-world Examples', () {
      test('models typical male user profile wanting to lose weight', () {
        final profile = UserProfile(
          id: 'user_real_1',
          name: 'Ahmad Rizki',
          gender: Gender.male,
          age: 28,
          weight: 85.0,
          height: 175.0,
          activityLevel: ActivityLevel.sedentary,
          goal: Goal.lose,
          bmr: 1848.75,
          tdee: 2218.5,
          targetCalories: 1719,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(profile.gender, Gender.male);
        expect(profile.goal, Goal.lose);
        expect(profile.targetCalories, lessThan(profile.tdee.round()));
        expect(profile.targetCalories, profile.tdee.round() - 500);
      });

      test('models typical female user profile wanting to maintain weight', () {
        final profile = UserProfile(
          id: 'user_real_2',
          name: 'Siti Nurhaliza',
          gender: Gender.female,
          age: 25,
          weight: 55.0,
          height: 160.0,
          activityLevel: ActivityLevel.moderate,
          goal: Goal.maintain,
          bmr: 1264.0,
          tdee: 1959.2,
          targetCalories: 1959,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(profile.gender, Gender.female);
        expect(profile.goal, Goal.maintain);
        expect(profile.targetCalories, closeTo(profile.tdee, 1));
      });

      test('models active user profile wanting to gain weight', () {
        final profile = UserProfile(
          id: 'user_real_3',
          name: 'Budi Santoso',
          gender: Gender.male,
          age: 22,
          weight: 65.0,
          height: 178.0,
          activityLevel: ActivityLevel.veryActive,
          goal: Goal.gain,
          bmr: 1639.0,
          tdee: 3114.1,
          targetCalories: 3614,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(profile.activityLevel, ActivityLevel.veryActive);
        expect(profile.goal, Goal.gain);
        expect(profile.targetCalories, greaterThan(profile.tdee.round()));
        expect(profile.targetCalories, profile.tdee.round() + 500);
      });

      test('tracks profile update over time', () {
        // Initial profile
        final createdDate = DateTime(2024, 1, 1);
        final initial = UserProfile(
          id: 'user_progress',
          name: 'Progress Tracker',
          gender: Gender.male,
          age: 30,
          weight: 90.0,
          height: 175.0,
          activityLevel: ActivityLevel.light,
          goal: Goal.lose,
          bmr: 1923.75,
          tdee: 2645.16,
          targetCalories: 2145,
          createdAt: createdDate,
          updatedAt: createdDate,
        );

        // After 1 month of progress
        final updated = initial.copyWith(
          weight: 87.0,
          bmr: 1893.75,
          tdee: 2603.91,
          targetCalories: 2103,
          updatedAt: DateTime(2024, 2, 1),
        );

        expect(updated.weight, lessThan(initial.weight));
        expect(updated.bmr, lessThan(initial.bmr));
        expect(updated.updatedAt.isAfter(initial.updatedAt), true);
        expect(updated.createdAt, initial.createdAt); // Created date doesn't change
      });
    });

    group('Data Validation', () {
      test('profile maintains data consistency', () {
        final profile = UserProfile(
          id: 'user_valid',
          name: 'Valid User',
          gender: Gender.female,
          age: 27,
          weight: 60.0,
          height: 165.0,
          activityLevel: ActivityLevel.moderate,
          goal: Goal.maintain,
          bmr: 1345.25,
          tdee: 2085.14,
          targetCalories: 2085,
          createdAt: testDate,
          updatedAt: testDate,
        );

        // Validate relationships
        expect(profile.tdee, greaterThan(profile.bmr));
        expect(profile.targetCalories, closeTo(profile.tdee, 1));
        expect(profile.age, greaterThan(0));
        expect(profile.weight, greaterThan(0));
        expect(profile.height, greaterThan(0));
      });

      test('updated date should not be before created date', () {
        final profile = UserProfile(
          id: 'user_dates',
          name: 'Date Test',
          gender: Gender.male,
          age: 28,
          weight: 75.0,
          height: 180.0,
          activityLevel: ActivityLevel.moderate,
          goal: Goal.maintain,
          bmr: 1750.0,
          tdee: 2712.5,
          targetCalories: 2712,
          createdAt: DateTime(2024, 1, 1),
          updatedAt: DateTime(2024, 1, 15),
        );

        expect(profile.updatedAt.isAfter(profile.createdAt) ||
               profile.updatedAt.isAtSameMomentAs(profile.createdAt), true);
      });
    });
  });
}
