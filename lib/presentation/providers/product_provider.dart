import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

class ProductProvider with ChangeNotifier {
  final ProductRepository repository;
  bool isLoading = false;

  ProductProvider(this.repository);

  // Lấy danh sách realtime
  Stream<List<Product>> get productStream => repository.getProducts();

  // Thêm sản phẩm
  Future<void> addProduct(Product product, File? imageFile) async {
    _setLoading(true);
    try {
      await repository.addProduct(product, imageFile);
    } finally {
      _setLoading(false);
    }
  }

  // Cập nhật sản phẩm
  Future<void> updateProduct(Product product, File? imageFile) async {
    _setLoading(true);
    try {
      await repository.updateProduct(product, imageFile);
    } finally {
      _setLoading(false);
    }
  }

  // Xóa sản phẩm
  Future<void> deleteProduct(String id) async {
    await repository.deleteProduct(id);
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
}