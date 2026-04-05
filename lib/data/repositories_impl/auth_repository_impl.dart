import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Stream<String?> get authStateChanges => 
      remoteDataSource.authStateChanges.map((user) => user?.uid);

  @override
  Future<void> login(String email, String password) => remoteDataSource.login(email, password);

  @override
  Future<void> register(String email, String password) => remoteDataSource.register(email, password);

  @override
  Future<void> logout() => remoteDataSource.logout();
}