import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Biến lưu file ảnh người dùng chọn
File? _selectedImage;

// 1. Hàm mở thư viện để chọn ảnh (Yêu cầu 0.5 điểm)
Future<void> pickImage() async {
  final ImagePicker picker = ImagePicker();
  final XFile? image = await picker.pickImage(source: ImageSource.gallery);
  
  if (image != null) {
    _selectedImage = File(image.path);
  }
}

// 2. Hàm xử lý upload ảnh lên Storage và lưu data vào Firestore (Yêu cầu 8.0 điểm)
Future<void> uploadAndSaveProduct(String id, String name, String category, double price) async {
  String imageUrl = '';

  try {
    // Nếu có chọn ảnh thì upload lên Firebase Storage trước
      if (_selectedImage != null) {
        // Tạo tên file duy nhất bằng timestamp
      final ref = FirebaseStorage.instance.ref().child('product_images/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(_selectedImage!);
      // Lấy đường dẫn URL của ảnh sau khi upload xong
      imageUrl = await ref.getDownloadURL();
    }

    // Lưu dữ liệu vào Firestore Database (đúng 5 trường như yêu cầu)
    await FirebaseFirestore.instance.collection('products').doc(id).set({
      'idsanpham': id,
      'tensp': name,
      'loaisp': category,
      'gia': price,
      'hinhanh': imageUrl, // Lưu link ảnh vừa lấy được
    });
    
    print("Thêm sản phẩm thành công!");
  } catch (e) {
    print("Lỗi: $e");
  }
}