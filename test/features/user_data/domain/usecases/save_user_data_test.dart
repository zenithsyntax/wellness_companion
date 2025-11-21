import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:wellness_companion/core/errors/failures.dart';
import 'package:wellness_companion/features/user_data/domain/entities/user_entity.dart';
import 'package:wellness_companion/features/user_data/domain/repositories/user_data_repository.dart';
import 'package:wellness_companion/features/user_data/domain/usecases/save_user_data.dart';

class MockUserDataRepository extends Mock implements UserDataRepository {}

void main() {
  late SaveUserData usecase;
  late MockUserDataRepository mockRepository;

  setUp(() {
    mockRepository = MockUserDataRepository();
    usecase = SaveUserData(mockRepository);
  });

  final tUserEntity = UserEntity(
    name: 'John Doe',
    dateOfBirth: DateTime(2000, 1, 1),
    gender: 'Male',
    height: 175.0,
    weight: 70.0,
    primaryRole: 'Student',
  );

  test('should save user data through repository', () async {
    // arrange
    when(() => mockRepository.saveUserData(any()))
        .thenAnswer((_) async => Right(1));

    // act
    final result = await usecase(tUserEntity);

    // assert
    expect(result, Right(1));
    verify(() => mockRepository.saveUserData(tUserEntity)).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return failure when repository fails', () async {
    // arrange
    final tFailure = Failure.database(message: 'Database error');
    when(() => mockRepository.saveUserData(any()))
        .thenAnswer((_) async => Left(tFailure));

    // act
    final result = await usecase(tUserEntity);

    // assert
    expect(result, Left(tFailure));
    verify(() => mockRepository.saveUserData(tUserEntity)).called(1);
  });
}