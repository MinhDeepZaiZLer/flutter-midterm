import '../../domain/entities/product.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel extends Product {
  ProductModel({
    required super.id,
    required super.name,
    required super.category,
    required super.price,
    required super.imageUrl,
  });

  // Chuyển từ Firestore Document sang Model
  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id: data['idsanpham'] ?? '',
      name: data['tensp'] ?? '',
      category: data['loaisp'] ?? '',
      price: (data['gia'] ?? 0).toDouble(),
      imageUrl: data['hinhanh'] ?? '',
    );
  }

  // Chuyển từ Model sang định dạng Map để lưu vào Firestore 
  Map<String, dynamic> toMap() {
    return {
      'idsanpham': id,
      'tensp': name,
      'loaisp': category,
      'gia': price,
      'hinhanh': imageUrl,
    };
  }
}