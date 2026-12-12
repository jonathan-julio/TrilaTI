import '../../../../core/error/failure.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dataSource);

  final AuthRemoteDataSource _dataSource;

  @override
  Future<User> loginWithSigaa() async {
    try {
      return await _dataSource.loginWithSigaa();
    } catch (_) {
      throw const Failure('Não foi possível entrar. Tente novamente.');
    }
  }
}
