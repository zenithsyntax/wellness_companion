import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class UserDataRepository {
  Future<Either<Failure, int>> saveUserData(UserEntity user);
  Future<Either<Failure, UserEntity?>> getUserData(int id);
 
}
