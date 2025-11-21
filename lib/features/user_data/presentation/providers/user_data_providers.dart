import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/user_data_local_datasource.dart';
import '../../data/repositories/user_data_repository_impl.dart';
import '../../domain/repositories/user_data_repository.dart';
import '../../domain/usecases/save_user_data.dart';
import '../../domain/entities/user_entity.dart';

final localDataSourceProvider = Provider<UserDataLocalDataSource>((ref) {
  return UserDataLocalDataSourceImpl();
});

final userDataRepositoryProvider = Provider<UserDataRepository>((ref) {
  final localDataSource = ref.read(localDataSourceProvider);
  return UserDataRepositoryImpl(localDataSource);
});

final saveUserDataUseCaseProvider = Provider<SaveUserData>((ref) {
  final repository = ref.read(userDataRepositoryProvider);
  return SaveUserData(repository);
});

final userDataStateProvider =
    StateNotifierProvider<UserDataNotifier, AsyncValue<int?>>((ref) {
  final saveUserData = ref.read(saveUserDataUseCaseProvider);
  return UserDataNotifier(saveUserData);
});

class UserDataNotifier extends StateNotifier<AsyncValue<int?>> {
  final SaveUserData _saveUserData;

  UserDataNotifier(this._saveUserData) : super(const AsyncValue.data(null));

  Future<void> saveUserData(UserEntity user) async {
    state = const AsyncValue.loading();
    
    final result = await _saveUserData(user);
    
    state = result.fold(
      (failure) => AsyncValue.error(failure.message, StackTrace.current),
      (id) => AsyncValue.data(id),
    );
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}