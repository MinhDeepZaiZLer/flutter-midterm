
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:midterm/data/datasources/auth_remote_data_source.dart';
import 'package:midterm/data/repositories_impl/auth_repository_impl.dart';
import 'package:midterm/firebase_options.dart';
import 'package:midterm/presentation/pages/login_page.dart';
import 'package:midterm/presentation/providers/auth_provider.dart';
import 'package:provider/provider.dart';

import 'data/datasources/remote_data_source.dart';
import 'data/repositories_impl/product_repository_impl.dart';
import 'presentation/providers/product_provider.dart';
import 'presentation/pages/product_list_page.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Khởi tạo các Core
  final remoteDataSource = RemoteDataSource();
  final productRepository = ProductRepositoryImpl(remoteDataSource);
  
  final authRemoteDataSource = AuthRemoteDataSource();
  final authRepository = AuthRepositoryImpl(authRemoteDataSource);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductProvider(productRepository)),
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepository)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Đề thi giữa kỳ - Admin',
      theme: ThemeData(primarySwatch: Colors.indigo),
      // Auth Wrapper: Tự động điều hướng
      home: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return StreamBuilder<String?>(
            stream: authProvider.authStateStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }
              // Nếu có ID -> Đã đăng nhập -> Vào trang Quản lý
              if (snapshot.hasData && snapshot.data != null) {
                return const ProductListPage();
              }
              // Nếu không -> Về trang Đăng nhập
              return const LoginPage();
            },
          );
        },
      ),
    );
  }
}