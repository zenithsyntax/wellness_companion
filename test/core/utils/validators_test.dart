import 'package:flutter_test/flutter_test.dart';
import 'package:wellness_companion/core/utils/validators.dart';

void main() {
  group('Validators', () {
    group('validateName', () {
      test('should return null for valid name', () {
        expect(Validators.validateName('John Doe'), null);
        expect(Validators.validateName('Jane Smith'), null);
      });

      test('should return error for empty name', () {
        expect(Validators.validateName(''), isNotNull);
        expect(Validators.validateName(null), isNotNull);
        expect(Validators.validateName('   '), isNotNull);
      });

      test('should return error for name shorter than 2 characters', () {
        expect(Validators.validateName('J'), isNotNull);
      });

      test('should return error for name longer than 50 characters', () {
        final longName = 'A' * 51;
        expect(Validators.validateName(longName), isNotNull);
      });

      test('should return error for name with numbers', () {
        expect(Validators.validateName('John123'), isNotNull);
      });

      test('should return error for name with special characters', () {
        expect(Validators.validateName('John@Doe'), isNotNull);
      });
    });

    group('validateDateOfBirth', () {
      test('should return null for valid date', () {
        final validDate = DateTime(2000, 1, 1);
        expect(Validators.validateDateOfBirth(validDate), null);
      });

      test('should return error for null date', () {
        expect(Validators.validateDateOfBirth(null), isNotNull);
      });

      test('should return error for future date', () {
        final futureDate = DateTime.now().add(Duration(days: 1));
        expect(Validators.validateDateOfBirth(futureDate), isNotNull);
      });

      test('should return error for age less than 13', () {
        final recentDate = DateTime.now().subtract(Duration(days: 365 * 10));
        expect(Validators.validateDateOfBirth(recentDate), isNotNull);
      });

      test('should return error for age greater than 120', () {
        final ancientDate = DateTime.now().subtract(Duration(days: 365 * 125));
        expect(Validators.validateDateOfBirth(ancientDate), isNotNull);
      });
    });

    group('validateGender', () {
      test('should return null for valid genders', () {
        expect(Validators.validateGender('Male'), null);
        expect(Validators.validateGender('Female'), null);
        expect(Validators.validateGender('Other'), null);
      });

      test('should return error for invalid gender', () {
        expect(Validators.validateGender('InvalidGender'), isNotNull);
        expect(Validators.validateGender(''), isNotNull);
        expect(Validators.validateGender(null), isNotNull);
      });
    });

    group('validateHeight', () {
      test('should return null for valid height', () {
        expect(Validators.validateHeight('170'), null);
        expect(Validators.validateHeight('175.5'), null);
        expect(Validators.validateHeight('50'), null);
        expect(Validators.validateHeight('300'), null);
      });

      test('should return error for height below range', () {
        expect(Validators.validateHeight('49'), isNotNull);
        expect(Validators.validateHeight('30'), isNotNull);
      });

      test('should return error for height above range', () {
        expect(Validators.validateHeight('301'), isNotNull);
        expect(Validators.validateHeight('400'), isNotNull);
      });

      test('should return error for invalid input', () {
        expect(Validators.validateHeight('abc'), isNotNull);
        expect(Validators.validateHeight(''), isNotNull);
        expect(Validators.validateHeight(null), isNotNull);
      });
    });

    group('validateWeight', () {
      test('should return null for valid weight', () {
        expect(Validators.validateWeight('70'), null);
        expect(Validators.validateWeight('65.5'), null);
        expect(Validators.validateWeight('20'), null);
        expect(Validators.validateWeight('500'), null);
      });

      test('should return error for weight below range', () {
        expect(Validators.validateWeight('19'), isNotNull);
        expect(Validators.validateWeight('10'), isNotNull);
      });

      test('should return error for weight above range', () {
        expect(Validators.validateWeight('501'), isNotNull);
        expect(Validators.validateWeight('600'), isNotNull);
      });

      test('should return error for invalid input', () {
        expect(Validators.validateWeight('abc'), isNotNull);
        expect(Validators.validateWeight(''), isNotNull);
        expect(Validators.validateWeight(null), isNotNull);
      });
    });

    group('validatePrimaryRole', () {
      test('should return null for valid roles', () {
        expect(Validators.validatePrimaryRole('Student'), null);
        expect(Validators.validatePrimaryRole('Working Professional'), null);
        expect(Validators.validatePrimaryRole('Other'), null);
      });

      test('should return error for invalid role', () {
        expect(Validators.validatePrimaryRole('InvalidRole'), isNotNull);
        expect(Validators.validatePrimaryRole(''), isNotNull);
        expect(Validators.validatePrimaryRole(null), isNotNull);
      });
    });

    group('calculateAge', () {
      test('should calculate age correctly', () {
        final birthDate = DateTime(2000, 1, 1);
        final currentYear = DateTime.now().year;
        final expectedAge = currentYear - 2000;
        
        final age = Validators.calculateAge(birthDate);
        expect(age, anyOf(equals(expectedAge), equals(expectedAge - 1)));
      });

      test('should handle birthday not yet occurred this year', () {
        final now = DateTime.now();
        final futureMonth = now.month == 12 ? 1 : now.month + 1;
        final birthDate = DateTime(2000, futureMonth, 15);
        
        final age = Validators.calculateAge(birthDate);
        final currentYear = DateTime.now().year;
        
        expect(age, lessThanOrEqualTo(currentYear - 2000));
      });
    });
  });
}