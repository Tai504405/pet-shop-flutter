import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/product.dart';
import 'admin_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'track_order_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> products = [];
  List<Product> cart = [];
  int currentPage = 0;
  final int itemsPerPage = 10;
  String searchQuery = "";
  ScrollController _scrollController = ScrollController();
  bool _isAppBarVisible = true;
  bool _isPaginationVisible = false;
  String userRole = 'user';
  int notificationCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
    _loadProducts();
    _fetchNotificationCount();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels > _scrollController.position.minScrollExtent) {
        if (_isAppBarVisible) setState(() => _isAppBarVisible = false);
        if (!_isPaginationVisible && _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 50) {
          setState(() => _isPaginationVisible = true);
        }
      } else {
        if (!_isAppBarVisible) setState(() => _isAppBarVisible = true);
        if (_isPaginationVisible) setState(() => _isPaginationVisible = false);
      }
    });
  }

  Future<void> _fetchUserRole() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      final snapshot = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
      setState(() {
        userRole = snapshot.data()?['role'] ?? 'user';
      });
    }
  }

  Future<void> _fetchNotificationCount() async {
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email != null && userRole != 'admin') {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('orders')
          .where('email', isEqualTo: email)
          .where('statusUpdated', isEqualTo: true)
          .get();
      setState(() {
        notificationCount = querySnapshot.docs.length;
      });
    }
  }

  Future<void> _loadProducts() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('products').get();
      setState(() {
        products = snapshot.docs.map((doc) {
          return Product.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
        }).toList();
      });
    } catch (e) {
      print("❌ Lỗi khi tải sản phẩm: $e");
    }
  }

  void addToCart(Product product) {
    setState(() {
      final index = cart.indexWhere((item) => item.productId == product.productId);
      if (index != -1) {
        cart[index].quantity += 1;
      } else {
        cart.add(Product(
          productId: product.productId,
          name: product.name,
          description: product.description,
          price: product.price,
          quantity: 1,
          category: product.category,
          imageUrl: product.imageUrl,
        ));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${product.name} đã được thêm vào giỏ!"),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );
  }

  void clearCartAndReturnHome() {
    setState(() {
      cart.clear();
      currentPage = 0;
      searchQuery = "";
    });
    _scrollController.animateTo(0, duration: Duration(milliseconds: 500), curve: Curves.easeOut);
  }

  int getTotalCartItems() {
    return cart.fold(0, (sum, item) => sum + item.quantity);
  }

  void _showEditDialog(Product product) {
    final nameCtrl = TextEditingController(text: product.name);
    final descCtrl = TextEditingController(text: product.description);
    final priceCtrl = TextEditingController(text: product.price.toString());
    final qtyCtrl = TextEditingController(text: product.quantity.toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Chỉnh sửa sản phẩm"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameCtrl, decoration: InputDecoration(labelText: "Tên")),
              TextField(controller: descCtrl, decoration: InputDecoration(labelText: "Mô tả")),
              TextField(controller: priceCtrl, decoration: InputDecoration(labelText: "Giá"), keyboardType: TextInputType.number),
              TextField(controller: qtyCtrl, decoration: InputDecoration(labelText: "Số lượng"), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('products').doc(product.productId).update({
                'name': nameCtrl.text,
                'description': descCtrl.text,
                'price': double.tryParse(priceCtrl.text) ?? product.price,
                'quantity': int.tryParse(qtyCtrl.text) ?? product.quantity,
              });
              Navigator.pop(context);
              _loadProducts();
            },
            child: Text("Lưu"),
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Hủy"))
        ],
      ),
    );
  }

  void _showProductDetails(Product product) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(product.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Mô tả: ${product.description}"),
            SizedBox(height: 8),
            Text("Số lượng còn lại: ${product.quantity}"),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Đóng"))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = products
        .where((product) => product.name.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    final totalPages = (filteredProducts.length / itemsPerPage).ceil();
    final start = currentPage * itemsPerPage;
    final end = (start + itemsPerPage).clamp(0, filteredProducts.length);
    final displayedProducts = filteredProducts.sublist(start, end);

    return Scaffold(
      body: Stack(
        children: [
          // Hình nền gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.blueAccent.withOpacity(0.8),
                  Colors.white,
                ],
              ),
            ),
          ),
          // Nội dung chính
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 16, left: 16, right: 16, bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Logo và tiêu đề
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.store, color: Colors.white, size: 30),
                              SizedBox(width: 8),
                              Text(
                                "Pet Shop",
                                style: GoogleFonts.poppins(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          if (userRole != 'admin')
                            Stack(
                              alignment: Alignment.topRight,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.notifications, color: Colors.white, size: 28),
                                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TrackOrderScreen())),
                                ),
                                if (notificationCount > 0)
                                  CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Colors.red,
                                    child: Text(
                                      '$notificationCount',
                                      style: TextStyle(color: Colors.white, fontSize: 12),
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                      SizedBox(height: 16),
                      // Thanh tìm kiếm
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: "Tìm kiếm sản phẩm...",
                            hintStyle: GoogleFonts.poppins(color: Colors.grey),
                            prefixIcon: Icon(Icons.search, color: Colors.blueAccent),
                            border: InputBorder.none,
                          ),
                          onChanged: (value) => setState(() {
                            searchQuery = value;
                            currentPage = 0;
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Danh sách sản phẩm
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = displayedProducts[index];
                      Uint8List? imageBytes;
                      try {
                        imageBytes = base64Decode(product.imageUrl);
                      } catch (e) {
                        imageBytes = null;
                      }
                      return GestureDetector(
                        onTap: () => _showProductDetails(product),
                        child: Container(
                          margin: EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Hình ảnh sản phẩm
                              ClipRRect(
                                borderRadius: BorderRadius.horizontal(left: Radius.circular(20)),
                                child: imageBytes != null
                                    ? Image.memory(
                                        imageBytes,
                                        width: 120,
                                        height: 120,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: 120,
                                        height: 120,
                                        color: Colors.grey[300],
                                        child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                                      ),
                              ),
                              // Thông tin sản phẩm
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: Colors.black87,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        "\$${product.price}",
                                        style: GoogleFonts.poppins(
                                          color: Colors.redAccent,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: ElevatedButton(
                                          onPressed: userRole == 'admin'
                                              ? () => _showEditDialog(product)
                                              : () => addToCart(product),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.orange,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                            elevation: 3,
                                          ),
                                          child: Text(
                                            userRole == 'admin' ? "Chỉnh sửa" : "Thêm vào giỏ",
                                            style: GoogleFonts.poppins(
                                              color: Colors.white,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: displayedProducts.length,
                  ),
                ),
              ),
              // Phân trang
              SliverToBoxAdapter(
                child: _isPaginationVisible
                    ? Container(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (currentPage > 0)
                                IconButton(
                                  icon: Icon(Icons.chevron_left, color: Colors.blueAccent),
                                  onPressed: () => setState(() => currentPage--),
                                ),
                              ...List.generate(totalPages, (index) {
                                final isActive = index == currentPage;
                                return Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 8),
                                  child: GestureDetector(
                                    onTap: () => setState(() => currentPage = index),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: isActive ? Colors.blueAccent : Colors.grey[200],
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        "${index + 1}",
                                        style: TextStyle(
                                          color: isActive ? Colors.white : Colors.black,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              if (currentPage < totalPages - 1)
                                IconButton(
                                  icon: Icon(Icons.chevron_right, color: Colors.blueAccent),
                                  onPressed: () => setState(() => currentPage++),
                                ),
                            ],
                          ),
                        ),
                      )
                    : SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ),
      // Bottom Navigation Bar
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueAccent, Colors.blue],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          selectedItemColor: Colors.orange,
          unselectedItemColor: Colors.white70,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Trang chủ"),
            if (userRole != 'admin')
              BottomNavigationBarItem(
                icon: Stack(
                  children: [
                    Icon(Icons.shopping_cart),
                    if (getTotalCartItems() > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                          child: Text(
                            getTotalCartItems().toString(),
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
                label: "Giỏ hàng",
              ),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Tài khoản"),
            BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: "Đơn hàng"),
          ],
          onTap: (index) {
            if (index == 0) {
              _scrollController.animateTo(0, duration: Duration(milliseconds: 500), curve: Curves.easeOut);
            } else if (index == 1 && userRole != 'admin') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CartScreen(
                    cart: cart,
                    onRemove: (index) => setState(() => cart.removeAt(index)),
                    onUpdateQuantity: (product, quantity) {
                      setState(() {
                        final i = cart.indexWhere((p) => p.productId == product.productId);
                        if (i != -1) cart[i].quantity = quantity;
                      });
                    },
                    onOrderSuccess: clearCartAndReturnHome,
                  ),
                ),
              );
            } else if ((userRole != 'admin' && index == 2) || (userRole == 'admin' && index == 1)) {
              Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen()));
            } else {
              Navigator.push(context, MaterialPageRoute(builder: (_) => TrackOrderScreen()));
            }
          },
        ),
      ),
    );
  }
}