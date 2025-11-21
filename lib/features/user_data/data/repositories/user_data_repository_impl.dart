import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_data_repository.dart';
import '../datasources/user_data_local_datasource.dart';
import '../models/user_model.dart';

class UserDataRepositoryImpl implements UserDataRepository {
  final UserDataLocalDataSource localDataSource;

  UserDataRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, int>> saveUserData(UserEntity user) async {
    try {
      final userModel = UserModel.fromEntity(user);
      final id = await localDataSource.insertUserData(userModel);
      return Right(id);
    } catch (e) {
      return Left(Failure.database(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getUserData(int id) async {
    try {
      final userModel = await localDataSource.getUserData(id);
      return Right(userModel?.toEntity());
    } catch (e) {
      return Left(Failure.database(message: e.toString()));
    }
  }


  
}