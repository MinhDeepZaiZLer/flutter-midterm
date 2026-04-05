
import 'dart:io';

import 'package:midterm/data/datasources/remote_data_source.dart';
import 'package:midterm/data/models/product_model.dart';
import 'package:midterm/domain/entities/product.dart';
import 'package:midterm/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final RemoteDataSource remoteDataSource;

  ProductRepositoryImpl(this.remoteDataSource);

  @override
  Stream<List<Product>> getProducts() {
    return remoteDataSource.getProductsStream();
  }

  @override
  Future<void> addProduct(Product product, File? imageFile) async {
    String finalImageUrl = product.imageUrl;
    if (imageFile != null) {
      finalImageUrl = await remoteDataSource.uploadImageToImgBB(imageFile);
    }

    final productModel = ProductModel(
      id: product.id,
      name: product.name,
      category: product.category,
      price: product.price,
      imageUrl: finalImageUrl,
    );
    await remoteDataSource.saveProductToFirestore(productModel);
  }

  @override
  Future<void> updateProduct(Product product, File? imageFile) async {
    // Tương tự Add (Firestore dùng .set() với cùng ID sẽ tự động cập nhật)
    await addProduct(product, imageFile);
  }

  @override
  Future<void> deleteProduct(String id) async {
    await remoteDataSource.deleteProductFromFirestore(id);
  }
}