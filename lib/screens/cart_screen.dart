import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class CartScreen extends StatefulWidget {
  final List<Product> cart;
  final Function(int) onRemove;
  final Function(Product, int) onUpdateQuantity;
  final VoidCallback? onOrderSuccess;

  CartScreen({
    required this.cart,
    required this.onRemove,
    required this.onUpdateQuantity,
    this.onOrderSuccess,
  });

  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  void removeItem(int index) {
    setState(() {
      widget.cart.removeAt(index);
    });
  }

  double getTotalPrice() {
    return widget.cart.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  Future<void> _placeOrder() async {
    double total = getTotalPrice();

    if (ProfileScreen.userInfo['fullName'] == null || ProfileScreen.userInfo['address'] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please complete your profile information to proceed")),
      );
      return;
    }

    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference orders = firestore.collection('orders');

    Map<String, dynamic> orderData = {
      'userName': ProfileScreen.userInfo['fullName'],
      'address': ProfileScreen.userInfo['address'],
      'phone': ProfileScreen.userInfo['phone'],
      'email': ProfileScreen.userInfo['email'],
      'products': widget.cart.map((product) {
        return {
          'productName': product.name,
          'quantity': product.quantity,
          'price': product.price,
        };
      }).toList(),
      'totalPrice': total,
      'status': 'Đang chờ xử lý',
      'orderDate': Timestamp.now(),
      'statusUpdated': false,
    };

    try {
      await orders.add(orderData);

      for (var product in widget.cart) {
        final productRef = firestore.collection('products').doc(product.productId);
        await firestore.runTransaction((transaction) async {
          final snapshot = await transaction.get(productRef);
          if (snapshot.exists) {
            final currentQty = snapshot['quantity'] ?? 0;
            final newQty = currentQty - product.quantity;
            transaction.update(productRef, {'quantity': newQty.clamp(0, currentQty)});
          }
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Order placed successfully")));

      if (widget.onOrderSuccess != null) {
        widget.onOrderSuccess!();
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen()),
        (Route<dynamic> route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to place order: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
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
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 16,
                    left: 16,
                    right: 16,
                    bottom: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.arrow_back, color: Colors.white, size: 28),
                            onPressed: () => Navigator.pop(context, true),
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Giỏ hàng của bạn",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      if (widget.cart.isNotEmpty)
                        Text(
                          "${widget.cart.length} sản phẩm",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // Danh sách sản phẩm trong giỏ
              widget.cart.isEmpty
                  ? SliverToBoxAdapter(
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.7,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.shopping_cart_outlined,
                                size: 80,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: 16),
                              Text(
                                "Giỏ hàng của bạn trống",
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                "Hãy thêm sản phẩm để tiếp tục!",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final product = widget.cart[index];
                            Uint8List? imageBytes;
                            try {
                              imageBytes = base64Decode(product.imageUrl);
                            } catch (e) {
                              imageBytes = null;
                            }
                            return Dismissible(
                              key: Key(product.name),
                              direction: DismissDirection.endToStart,
                              onDismissed: (direction) {
                                setState(() => widget.cart.removeAt(index));
                              },
                              background: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Colors.redAccent, Colors.red],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                alignment: Alignment.centerRight,
                                padding: EdgeInsets.symmetric(horizontal: 20),
                                child: Icon(Icons.delete, color: Colors.white),
                              ),
                              child: Container(
                                margin: EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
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
                                      borderRadius: BorderRadius.horizontal(left: Radius.circular(15)),
                                      child: imageBytes != null
                                          ? Image.memory(
                                              imageBytes,
                                              width: 100,
                                              height: 100,
                                              fit: BoxFit.cover,
                                            )
                                          : Container(
                                              width: 100,
                                              height: 100,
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
                                              style: TextStyle(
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
                                              style: TextStyle(
                                                color: Colors.redAccent,
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            SizedBox(height: 8),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    IconButton(
                                                      onPressed: () {
                                                        if (product.quantity > 1) {
                                                          setState(() => product.quantity--);
                                                        }
                                                      },
                                                      icon: Container(
                                                        padding: EdgeInsets.all(4),
                                                        decoration: BoxDecoration(
                                                          color: Colors.grey[200],
                                                          shape: BoxShape.circle,
                                                        ),
                                                        child: Icon(Icons.remove, size: 20, color: Colors.black54),
                                                      ),
                                                    ),
                                                    Text(
                                                      "${product.quantity}",
                                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                                    ),
                                                    IconButton(
                                                      onPressed: () => setState(() => product.quantity++),
                                                      icon: Container(
                                                        padding: EdgeInsets.all(4),
                                                        decoration: BoxDecoration(
                                                          color: Colors.grey[200],
                                                          shape: BoxShape.circle,
                                                        ),
                                                        child: Icon(Icons.add, size: 20, color: Colors.black54),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                IconButton(
                                                  onPressed: () => setState(() => widget.cart.removeAt(index)),
                                                  icon: Icon(Icons.delete, color: Colors.redAccent),
                                                ),
                                              ],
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
                          childCount: widget.cart.length,
                        ),
                      ),
                    ),
              // Tổng giá và nút đặt hàng
              if (widget.cart.isNotEmpty)
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Tổng cộng:",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                "\$${getTotalPrice().toStringAsFixed(2)}",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _placeOrder,
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.orange, Colors.deepOrange],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              constraints: BoxConstraints(minHeight: 50),
                              child: Text(
                                "Đặt hàng ngay",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}