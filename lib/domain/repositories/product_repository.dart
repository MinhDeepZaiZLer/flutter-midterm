import 'dart:io';
import '../entities/product.dart';

abstract class ProductRepository {
  Stream<List<Product>> getProducts();
  Future<void> addProduct(Product product, File? imageFile);
  Future<void> updateProduct(Product product, File? imageFile);
  Future<void> deleteProduct(String id);
}