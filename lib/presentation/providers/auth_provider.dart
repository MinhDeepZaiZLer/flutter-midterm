import 'package:flutter/material.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository repository;
  bool isLoading = false;

  AuthProvider(this.repository);

  // Lắng nghe xem Admin đã đăng nhập hay chưa
  Stream<String?> get authStateStream => repository.authStateChanges;

  Future<bool> authenticate(String email, String password, bool isLogin) async {
    isLoading = true;
    notifyListeners();
    try {
      if (isLogin) {
        await repository.login(email, password);
      } else {
        await repository.register(email, password);
      }
      return true; // Thành công
    } catch (e) {
      return false; // Thất bại
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await repository.logout();
  }
}