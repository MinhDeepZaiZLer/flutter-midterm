import 'package:flutter/material.dart';
import 'package:midterm/domain/entities/product.dart';
import 'package:midterm/presentation/pages/product_form_page.dart';
import 'package:midterm/presentation/providers/auth_provider.dart';
import 'package:midterm/presentation/providers/product_provider.dart';
import 'package:provider/provider.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  // 1. Khai báo biến lưu trạng thái tìm kiếm và sắp xếp
  String _searchQuery = '';
  String _sortOption = 'name_asc'; // Mặc định sắp xếp Tên A-Z

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Sản phẩm Admin'),
        actions: [
          // 2. Thêm nút Sắp xếp (Sort) vào AppBar
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sắp xếp',
            onSelected: (value) {
              setState(() {
                _sortOption = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'name_asc', child: Text('Tên: A -> Z')),
              const PopupMenuItem(value: 'name_desc', child: Text('Tên: Z -> A')),
              const PopupMenuItem(value: 'price_asc', child: Text('Giá: Thấp -> Cao')),
              const PopupMenuItem(value: 'price_desc', child: Text('Giá: Cao -> Thấp')),
            ],
          ),
          // Nút Đăng xuất giữ nguyên
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 3. Thêm Thanh tìm kiếm (Search Bar)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Tìm kiếm tên sản phẩm...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (value) {
                // Cập nhật từ khóa tìm kiếm mỗi khi gõ phím
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          
          // 4. Bọc StreamBuilder trong Expanded để chiếm phần không gian còn lại
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: provider.productStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Chưa có dữ liệu'));
                }

                // Lấy danh sách gốc từ Firebase
                List<Product> products = snapshot.data!;

                // XỬ LÝ TÌM KIẾM (Lọc danh sách)
                if (_searchQuery.isNotEmpty) {
                  products = products.where((p) {
                    return p.name.toLowerCase().contains(_searchQuery);
                  }).toList();
                }

                // XỬ LÝ SẮP XẾP
                products.sort((a, b) {
                  switch (_sortOption) {
                    case 'name_asc':
                      return a.name.compareTo(b.name);
                    case 'name_desc':
                      return b.name.compareTo(a.name);
                    case 'price_asc':
                      return a.price.compareTo(b.price);
                    case 'price_desc':
                      return b.price.compareTo(a.price);
                    default:
                      return 0;
                  }
                });

                // Hiển thị thông báo nếu tìm không thấy
                if (products.isEmpty) {
                  return const Center(child: Text('Không tìm thấy sản phẩm nào.'));
                }

                return ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        leading: product.imageUrl.isNotEmpty
                            ? Image.network(
                                product.imageUrl,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              )
                            : const Icon(Icons.image, size: 50),
                        title: Text(product.name),
                        subtitle: Text(
                          'Loại: ${product.category} - Giá: ${product.price}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductFormPage(product: product),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => provider.deleteProduct(product.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProductFormPage()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}