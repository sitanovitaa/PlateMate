import 'package:flutter_test/flutter_test.dart';
import 'package:platemate/utils/validators.dart';

void main() {
  group('Validators', () {
    group('validateEmail', () {
      test('returns null for valid email', () {
        // Arrange & Act
        final result1 = Validators.validateEmail('user@example.com');
        final result2 = Validators.validateEmail('test.user@domain.co.id');
        final result3 = Validators.validateEmail('name+tag@company.org');
        final result4 = Validators.validateEmail('user123@test-domain.com');

        // Assert
        expect(result1, isNull);
        expect(result2, isNull);
        expect(result3, isNull);
        expect(result4, isNull);
      });

      test('returns error for empty email', () {
        // Arrange & Act
        final result = Validators.validateEmail('');

        // Assert
        expect(result, 'Email tidak boleh kosong');
      });

      test('returns error for null email', () {
        // Arrange & Act
        final result = Validators.validateEmail(null);

        // Assert
        expect(result, 'Email tidak boleh kosong');
      });

      test('returns error for email without @', () {
        // Arrange & Act
        final result = Validators.validateEmail('userexample.com');

        // Assert
        expect(result, 'Email tidak valid');
      });

      test('returns error for email without domain', () {
        // Arrange & Act
        final result1 = Validators.validateEmail('user@');
        final result2 = Validators.validateEmail('user@domain');

        // Assert
        expect(result1, 'Email tidak valid');
        expect(result2, 'Email tidak valid');
      });

      test('returns error for email without username', () {
        // Arrange & Act
        final result = Validators.validateEmail('@example.com');

        // Assert
        expect(result, 'Email tidak valid');
      });

      test('returns error for email with spaces', () {
        // Arrange & Act
        final result1 = Validators.validateEmail('user @example.com');
        final result2 = Validators.validateEmail('user@ example.com');
        final result3 = Validators.validateEmail('user @example .com');

        // Assert
        expect(result1, 'Email tidak valid');
        expect(result2, 'Email tidak valid');
        expect(result3, 'Email tidak valid');
      });

      test('returns error for invalid email formats', () {
        // Arrange & Act
        // Note: Basic regex validator, doesn't catch all RFC violations
        final result1 = Validators.validateEmail('user@domain');
        final result2 = Validators.validateEmail('user.domain.com');
        final result3 = Validators.validateEmail('user @domain.com');

        // Assert
        expect(result1, 'Email tidak valid');
        expect(result2, 'Email tidak valid');
        expect(result3, 'Email tidak valid');
      });

      test('accepts email with numbers', () {
        // Arrange & Act
        final result = Validators.validateEmail('user123@example456.com');

        // Assert
        expect(result, isNull);
      });
    });

    group('validatePassword', () {
      test('returns null for valid password (6+ characters)', () {
        // Arrange & Act
        final result1 = Validators.validatePassword('123456');
        final result2 = Validators.validatePassword('password');
        final result3 = Validators.validatePassword('MyP@ssw0rd!');
        final result4 = Validators.validatePassword('a'.padRight(20, 'b'));

        // Assert
        expect(result1, isNull);
        expect(result2, isNull);
        expect(result3, isNull);
        expect(result4, isNull);
      });

      test('returns error for empty password', () {
        // Arrange & Act
        final result = Validators.validatePassword('');

        // Assert
        expect(result, 'Password tidak boleh kosong');
      });

      test('returns error for null password', () {
        // Arrange & Act
        final result = Validators.validatePassword(null);

        // Assert
        expect(result, 'Password tidak boleh kosong');
      });

      test('returns error for password less than 6 characters', () {
        // Arrange & Act
        final result1 = Validators.validatePassword('12345');
        final result2 = Validators.validatePassword('pass');
        final result3 = Validators.validatePassword('a');

        // Assert
        expect(result1, 'Password minimal 6 karakter');
        expect(result2, 'Password minimal 6 karakter');
        expect(result3, 'Password minimal 6 karakter');
      });

      test('accepts password with exactly 6 characters', () {
        // Arrange & Act
        final result = Validators.validatePassword('pass12');

        // Assert
        expect(result, isNull);
      });

      test('accepts password with spaces', () {
        // Arrange & Act
        final result = Validators.validatePassword('pass word 123');

        // Assert
        expect(result, isNull);
      });

      test('accepts password with special characters', () {
        // Arrange & Act
        final result = Validators.validatePassword('P@ss!#\$%^&*()');

        // Assert
        expect(result, isNull);
      });
    });

    group('validateName', () {
      test('returns null for valid name', () {
        // Arrange & Act
        final result1 = Validators.validateName('John Doe');
        final result2 = Validators.validateName('Alice');
        final result3 = Validators.validateName('Bob Smith Jr.');
        final result4 = Validators.validateName('Maria García');

        // Assert
        expect(result1, isNull);
        expect(result2, isNull);
        expect(result3, isNull);
        expect(result4, isNull);
      });

      test('returns error for empty name', () {
        // Arrange & Act
        final result = Validators.validateName('');

        // Assert
        expect(result, 'Nama tidak boleh kosong');
      });

      test('returns error for null name', () {
        // Arrange & Act
        final result = Validators.validateName(null);

        // Assert
        expect(result, 'Nama tidak boleh kosong');
      });

      test('returns error for whitespace-only name', () {
        // Arrange & Act
        final result1 = Validators.validateName('   ');
        final result2 = Validators.validateName('\t\t');
        final result3 = Validators.validateName('\n');

        // Assert
        expect(result1, 'Nama tidak boleh kosong');
        expect(result2, 'Nama tidak boleh kosong');
        expect(result3, 'Nama tidak boleh kosong');
      });

      test('accepts name with leading/trailing spaces (after trim)', () {
        // Arrange & Act
        final result1 = Validators.validateName('  John  ');
        final result2 = Validators.validateName('\tAlice\n');

        // Assert
        expect(result1, isNull);
        expect(result2, isNull);
      });

      test('accepts name with numbers', () {
        // Arrange & Act
        final result = Validators.validateName('John Doe 3rd');

        // Assert
        expect(result, isNull);
      });
    });

    group('validateNumber', () {
      test('returns null for valid number', () {
        // Arrange & Act
        final result1 = Validators.validateNumber('123');
        final result2 = Validators.validateNumber('45.67');
        final result3 = Validators.validateNumber('0');
        final result4 = Validators.validateNumber('1000.5');

        // Assert
        expect(result1, isNull);
        expect(result2, isNull);
        expect(result3, isNull);
        expect(result4, isNull);
      });

      test('returns error for empty number', () {
        // Arrange & Act
        final result = Validators.validateNumber('');

        // Assert
        expect(result, 'Nilai tidak boleh kosong');
      });

      test('returns error for null number', () {
        // Arrange & Act
        final result = Validators.validateNumber(null);

        // Assert
        expect(result, 'Nilai tidak boleh kosong');
      });

      test('returns error for non-numeric value', () {
        // Arrange & Act
        final result1 = Validators.validateNumber('abc');
        final result2 = Validators.validateNumber('12.34.56');
        final result3 = Validators.validateNumber('12a34');

        // Assert
        expect(result1, 'Nilai harus berupa angka');
        expect(result2, 'Nilai harus berupa angka');
        expect(result3, 'Nilai harus berupa angka');
      });

      test('validates minimum value constraint', () {
        // Arrange & Act
        final result1 = Validators.validateNumber('5', min: 10);
        final result2 = Validators.validateNumber('10', min: 10);
        final result3 = Validators.validateNumber('15', min: 10);

        // Assert
        expect(result1, 'Nilai minimal 10.0');
        expect(result2, isNull);
        expect(result3, isNull);
      });

      test('validates maximum value constraint', () {
        // Arrange & Act
        final result1 = Validators.validateNumber('100', max: 50);
        final result2 = Validators.validateNumber('50', max: 50);
        final result3 = Validators.validateNumber('25', max: 50);

        // Assert
        expect(result1, 'Nilai maksimal 50.0');
        expect(result2, isNull);
        expect(result3, isNull);
      });

      test('validates both min and max constraints', () {
        // Arrange & Act
        final result1 = Validators.validateNumber('5', min: 10, max: 50);
        final result2 = Validators.validateNumber('30', min: 10, max: 50);
        final result3 = Validators.validateNumber('60', min: 10, max: 50);

        // Assert
        expect(result1, 'Nilai minimal 10.0');
        expect(result2, isNull);
        expect(result3, 'Nilai maksimal 50.0');
      });

      test('accepts negative numbers when no min constraint', () {
        // Arrange & Act
        final result = Validators.validateNumber('-10');

        // Assert
        expect(result, isNull);
      });

      test('accepts decimal numbers', () {
        // Arrange & Act
        final result1 = Validators.validateNumber('123.456');
        final result2 = Validators.validateNumber('0.5');

        // Assert
        expect(result1, isNull);
        expect(result2, isNull);
      });
    });

    group('validateAge', () {
      test('returns null for valid age', () {
        // Arrange & Act
        final result1 = Validators.validateAge('25');
        final result2 = Validators.validateAge('1');
        final result3 = Validators.validateAge('120');
        final result4 = Validators.validateAge('45');

        // Assert
        expect(result1, isNull);
        expect(result2, isNull);
        expect(result3, isNull);
        expect(result4, isNull);
      });

      test('returns error for empty age', () {
        // Arrange & Act
        final result = Validators.validateAge('');

        // Assert
        expect(result, 'Usia tidak boleh kosong');
      });

      test('returns error for null age', () {
        // Arrange & Act
        final result = Validators.validateAge(null);

        // Assert
        expect(result, 'Usia tidak boleh kosong');
      });

      test('returns error for non-numeric age', () {
        // Arrange & Act
        final result1 = Validators.validateAge('abc');
        final result2 = Validators.validateAge('25.5');
        final result3 = Validators.validateAge('twenty');

        // Assert
        expect(result1, 'Usia harus berupa angka');
        expect(result2, 'Usia harus berupa angka');
        expect(result3, 'Usia harus berupa angka');
      });

      test('returns error for age below 1', () {
        // Arrange & Act
        final result1 = Validators.validateAge('0');
        final result2 = Validators.validateAge('-5');

        // Assert
        expect(result1, 'Usia harus antara 1-120 tahun');
        expect(result2, 'Usia harus antara 1-120 tahun');
      });

      test('returns error for age above 120', () {
        // Arrange & Act
        final result = Validators.validateAge('121');

        // Assert
        expect(result, 'Usia harus antara 1-120 tahun');
      });

      test('accepts boundary values 1 and 120', () {
        // Arrange & Act
        final result1 = Validators.validateAge('1');
        final result2 = Validators.validateAge('120');

        // Assert
        expect(result1, isNull);
        expect(result2, isNull);
      });
    });

    group('validateWeight', () {
      test('returns null for valid weight', () {
        // Arrange & Act
        final result1 = Validators.validateWeight('70');
        final result2 = Validators.validateWeight('20');
        final result3 = Validators.validateWeight('300');
        final result4 = Validators.validateWeight('68.5');

        // Assert
        expect(result1, isNull);
        expect(result2, isNull);
        expect(result3, isNull);
        expect(result4, isNull);
      });

      test('returns error for empty weight', () {
        // Arrange & Act
        final result = Validators.validateWeight('');

        // Assert
        expect(result, 'Berat badan tidak boleh kosong');
      });

      test('returns error for null weight', () {
        // Arrange & Act
        final result = Validators.validateWeight(null);

        // Assert
        expect(result, 'Berat badan tidak boleh kosong');
      });

      test('returns error for non-numeric weight', () {
        // Arrange & Act
        final result1 = Validators.validateWeight('abc');
        final result2 = Validators.validateWeight('70kg');

        // Assert
        expect(result1, 'Berat badan harus berupa angka');
        expect(result2, 'Berat badan harus berupa angka');
      });

      test('returns error for weight below 20 kg', () {
        // Arrange & Act
        final result1 = Validators.validateWeight('19.9');
        final result2 = Validators.validateWeight('10');

        // Assert
        expect(result1, 'Berat badan harus antara 20-300 kg');
        expect(result2, 'Berat badan harus antara 20-300 kg');
      });

      test('returns error for weight above 300 kg', () {
        // Arrange & Act
        final result = Validators.validateWeight('300.1');

        // Assert
        expect(result, 'Berat badan harus antara 20-300 kg');
      });

      test('accepts boundary values 20 and 300', () {
        // Arrange & Act
        final result1 = Validators.validateWeight('20');
        final result2 = Validators.validateWeight('300');

        // Assert
        expect(result1, isNull);
        expect(result2, isNull);
      });

      test('accepts decimal weight values', () {
        // Arrange & Act
        final result = Validators.validateWeight('68.75');

        // Assert
        expect(result, isNull);
      });
    });

    group('validateHeight', () {
      test('returns null for valid height', () {
        // Arrange & Act
        final result1 = Validators.validateHeight('175');
        final result2 = Validators.validateHeight('50');
        final result3 = Validators.validateHeight('250');
        final result4 = Validators.validateHeight('165.5');

        // Assert
        expect(result1, isNull);
        expect(result2, isNull);
        expect(result3, isNull);
        expect(result4, isNull);
      });

      test('returns error for empty height', () {
        // Arrange & Act
        final result = Validators.validateHeight('');

        // Assert
        expect(result, 'Tinggi badan tidak boleh kosong');
      });

      test('returns error for null height', () {
        // Arrange & Act
        final result = Validators.validateHeight(null);

        // Assert
        expect(result, 'Tinggi badan tidak boleh kosong');
      });

      test('returns error for non-numeric height', () {
        // Arrange & Act
        final result1 = Validators.validateHeight('abc');
        final result2 = Validators.validateHeight('175cm');

        // Assert
        expect(result1, 'Tinggi badan harus berupa angka');
        expect(result2, 'Tinggi badan harus berupa angka');
      });

      test('returns error for height below 50 cm', () {
        // Arrange & Act
        final result1 = Validators.validateHeight('49.9');
        final result2 = Validators.validateHeight('30');

        // Assert
        expect(result1, 'Tinggi badan harus antara 50-250 cm');
        expect(result2, 'Tinggi badan harus antara 50-250 cm');
      });

      test('returns error for height above 250 cm', () {
        // Arrange & Act
        final result = Validators.validateHeight('250.1');

        // Assert
        expect(result, 'Tinggi badan harus antara 50-250 cm');
      });

      test('accepts boundary values 50 and 250', () {
        // Arrange & Act
        final result1 = Validators.validateHeight('50');
        final result2 = Validators.validateHeight('250');

        // Assert
        expect(result1, isNull);
        expect(result2, isNull);
      });

      test('accepts decimal height values', () {
        // Arrange & Act
        final result = Validators.validateHeight('172.5');

        // Assert
        expect(result, isNull);
      });
    });

    group('Edge Cases', () {
      test('validates with leading/trailing whitespace in numbers', () {
        // Some implementations might trim, but these should fail
        final result1 = Validators.validateNumber('  123  ');
        final result2 = Validators.validateWeight(' 70 ');

        // These should either be null (if trim is applied) or error
        // Based on implementation, double.tryParse handles leading/trailing spaces
        expect(result1, isNull); // double.tryParse('  123  ') works
        expect(result2, isNull);
      });

      test('validates very large numbers', () {
        // Arrange & Act
        final result = Validators.validateNumber('999999999');

        // Assert
        expect(result, isNull);
      });

      test('validates zero values where applicable', () {
        // Zero should fail for weight and height (below minimum)
        final weightResult = Validators.validateWeight('0');
        final heightResult = Validators.validateHeight('0');
        final ageResult = Validators.validateAge('0');

        expect(weightResult, 'Berat badan harus antara 20-300 kg');
        expect(heightResult, 'Tinggi badan harus antara 50-250 cm');
        expect(ageResult, 'Usia harus antara 1-120 tahun');
      });
    });

    group('Real-world Validation Scenarios', () {
      test('validates complete user registration form', () {
        // Valid inputs
        expect(Validators.validateEmail('user@example.com'), isNull);
        expect(Validators.validatePassword('securePass123'), isNull);
        expect(Validators.validateName('John Doe'), isNull);
        expect(Validators.validateAge('25'), isNull);
        expect(Validators.validateWeight('70'), isNull);
        expect(Validators.validateHeight('175'), isNull);
      });

      test('validates form with invalid inputs', () {
        // Invalid inputs
        expect(Validators.validateEmail('invalid-email'), isNotNull);
        expect(Validators.validatePassword('short'), isNotNull);
        expect(Validators.validateName(''), isNotNull);
        expect(Validators.validateAge('150'), isNotNull);
        expect(Validators.validateWeight('10'), isNotNull);
        expect(Validators.validateHeight('300'), isNotNull);
      });

      test('validates profile update with partial data', () {
        // Some fields might be optional in profile update
        expect(Validators.validateWeight('75.5'), isNull);
        expect(Validators.validateHeight('180.5'), isNull);
      });
    });
  });
}
