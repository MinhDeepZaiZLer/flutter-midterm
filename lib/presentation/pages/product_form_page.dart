

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midterm/domain/entities/product.dart';
import 'package:midterm/presentation/providers/product_provider.dart';
import 'package:provider/provider.dart';

class ProductFormPage extends StatefulWidget {
  final Product? product; // Null = Thêm mới, Có data = Sửa

  const ProductFormPage({super.key, this.product});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _idController = TextEditingController();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  String _category = 'Điện thoại';
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _idController.text = widget.product!.id;
      _nameController.text = widget.product!.name;
      _priceController.text = widget.product!.price.toString();
      _category = widget.product!.category;
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  void _save() async {
    if (_idController.text.isEmpty || _nameController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng điền đủ thông tin')));
      return;
    }

    final provider = Provider.of<ProductProvider>(context, listen: false);
    final newProduct = Product(
      id: _idController.text,
      name: _nameController.text,
      category: _category,
      price: double.parse(_priceController.text),
      imageUrl: widget.product?.imageUrl ?? '', // Giữ ảnh cũ nếu có
    );

    if (widget.product == null) {
      await provider.addProduct(newProduct, _imageFile);
    } else {
      await provider.updateProduct(newProduct, _imageFile);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<ProductProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(widget.product == null ? 'Thêm Sản Phẩm' : 'Sửa Sản Phẩm')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150, width: 150, color: Colors.grey[200],
                  child: _imageFile != null
                      ? Image.file(_imageFile!, fit: BoxFit.cover)
                      : (widget.product != null && widget.product!.imageUrl.isNotEmpty)
                          ? Image.network(widget.product!.imageUrl, fit: BoxFit.cover)
                          : const Icon(Icons.add_a_photo, size: 50),
                ),
              ),
              TextField(
                controller: _idController,
                decoration: const InputDecoration(labelText: 'Mã sản phẩm (idsanpham)'),
                enabled: widget.product == null,
              ),
              TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Tên sản phẩm (tensp)')),
              DropdownButtonFormField<String>(
                value: _category,
                items: ['Điện thoại', 'Laptop', 'Phụ kiện'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _category = val!),
                decoration: const InputDecoration(labelText: 'Loại sản phẩm (loaisp)'),
              ),
              TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Giá (gia)'),
              ),
              const SizedBox(height: 20),
              isLoading 
                ? const CircularProgressIndicator() 
                : ElevatedButton(onPressed: _save, child: Text('Lưu thông tin')),
            ],
          ),
        ),
      ),
    );
  }
}