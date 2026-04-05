import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class RemoteDataSource {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  

  final String imgBBApiKey = 'afe3fd8042b3fc3a9a2847d81d2ec61c'; 

  // Hàm Upload Ảnh lên ImgBB
  Future<String> uploadImageToImgBB(File imageFile) async {
    final uri = Uri.parse('https://api.imgbb.com/1/upload?key=$imgBBApiKey');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

    final response = await request.send();
    if (response.statusCode == 200) {
      final responseData = await response.stream.bytesToString();
      final jsonMap = jsonDecode(responseData);
      return jsonMap['data']['url']; // Trả về link ảnh trực tiếp
    } else {
      throw Exception('Lỗi upload ảnh lên ImgBB');
    }
  }

  Stream<List<ProductModel>> getProductsStream() {
    return firestore.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
    });
  }

  Future<void> saveProductToFirestore(ProductModel product) async {
    await firestore.collection('products').doc(product.id).set(product.toMap());
  }

  Future<void> deleteProductFromFirestore(String id) async {
    await firestore.collection('products').doc(id).delete();
  }
}