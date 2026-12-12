import '../models/user_model.dart';
import 'auth_remote_datasource.dart';

/// API fake: simula latência de rede e devolve um JSON como o backend real faria.
class AuthFakeDataSource implements AuthRemoteDataSource {
  @override
  Future<UserModel> loginWithSigaa() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    return UserModel.fromJson(const {
      'id': '1',
      'name': 'Estudante BTI',
      'email': 'estudante@ufrn.edu.br',
    });
  }
}
