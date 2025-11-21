import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/user_data_repository.dart';

class SaveUserData {
  final UserDataRepository repository;

  SaveUserData(this.repository);

  Future<Either<Failure, int>> call(UserEntity user) async {
    return await repository.saveUserData(user);
  }
}