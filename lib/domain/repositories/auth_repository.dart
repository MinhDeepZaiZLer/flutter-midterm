abstract class AuthRepository {
  Stream<String?> get authStateChanges; // Trả về ID của Admin nếu đã đăng nhập
  Future<void> login(String email, String password);
  Future<void> register(String email, String password);
  Future<void> logout();
}