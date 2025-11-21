import 'package:flutter_test/flutter_test.dart';
import 'package:wellness_companion/features/user_data/data/models/user_model.dart';
import 'package:wellness_companion/features/user_data/domain/entities/user_entity.dart';

void main() {
  group('UserModel', () {
    final tUserModel = UserModel(
      id: 1,
      name: 'John Doe',
      dateOfBirth: DateTime(2000, 1, 1),
      gender: 'Male',
      height: 175.0,
      weight: 70.0,
      primaryRole: 'Student',
      createdAt: DateTime(2024, 1, 1),
    );

    test('should be a subtype of UserEntity', () {
      expect(tUserModel.toEntity(), isA<UserEntity>());
    });

    group('toEntity', () {
      test('should convert UserModel to UserEntity', () {
        final result = tUserModel.toEntity();

        expect(result.id, tUserModel.id);
        expect(result.name, tUserModel.name);
        expect(result.dateOfBirth, tUserModel.dateOfBirth);
        expect(result.gender, tUserModel.gender);
        expect(result.height, tUserModel.height);
        expect(result.weight, tUserModel.weight);
        expect(result.primaryRole, tUserModel.primaryRole);
      });
    });

    group('fromEntity', () {
      test('should convert UserEntity to UserModel', () {
        final entity = UserEntity(
          id: 1,
          name: 'John Doe',
          dateOfBirth: DateTime(2000, 1, 1),
          gender: 'Male',
          height: 175.0,
          weight: 70.0,
          primaryRole: 'Student',
          createdAt: DateTime(2024, 1, 1),
        );

        final result = UserModel.fromEntity(entity);

        expect(result.id, entity.id);
        expect(result.name, entity.name);
        expect(result.dateOfBirth, entity.dateOfBirth);
        expect(result.gender, entity.gender);
        expect(result.height, entity.height);
        expect(result.weight, entity.weight);
        expect(result.primaryRole, entity.primaryRole);
      });
    });

    group('toDatabase', () {
      test('should convert UserModel to database map', () {
        final result = tUserModel.toDatabase();

        expect(result['id'], 1);
        expect(result['name'], 'John Doe');
        expect(result['dateOfBirth'], '2000-01-01T00:00:00.000');
        expect(result['gender'], 'Male');
        expect(result['height'], 175.0);
        expect(result['weight'], 70.0);
        expect(result['primaryRole'], 'Student');
        expect(result['createdAt'], isNotNull);
      });
    });

    group('fromDatabase', () {
      test('should convert database map to UserModel', () {
        final map = {
          'id': 1,
          'name': 'John Doe',
          'dateOfBirth': '2000-01-01T00:00:00.000',
          'gender': 'Male',
          'height': 175.0,
          'weight': 70.0,
          'primaryRole': 'Student',
          'createdAt': '2024-01-01T00:00:00.000',
        };

        final result = UserModel.fromDatabase(map);

        expect(result.id, 1);
        expect(result.name, 'John Doe');
        expect(result.dateOfBirth, DateTime(2000, 1, 1));
        expect(result.gender, 'Male');
        expect(result.height, 175.0);
        expect(result.weight, 70.0);
        expect(result.primaryRole, 'Student');
      });
    });
  });
}