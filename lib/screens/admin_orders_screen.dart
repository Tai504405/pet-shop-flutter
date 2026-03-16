import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminOrdersScreen extends StatefulWidget {
  @override
  _AdminOrdersScreenState createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  final List<String> _statusOptions = [
    'Đang chờ xử lý',
    'Đang chuẩn bị',
    'Đang giao hàng',
    'Đã giao hàng',
    'Đã hủy'
  ];

  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({
        'status': newStatus,
        'statusUpdated': true,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Cập nhật trạng thái thành công!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi khi cập nhật: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Quản lý đơn hàng", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('orderDate', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Lỗi: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("Chưa có đơn hàng nào."));
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final data = order.data() as Map<String, dynamic>;
              final products = (data['products'] as List? ?? []);
              final String currentStatus = data['status'] ?? 'Đang chờ xử lý';

              return Card(
                margin: EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 4,
                child: ExpansionTile(
                  title: Text(
                    "Đơn hàng: ${data['userName'] ?? 'N/A'}",
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "Tổng tiền: \$${data['totalPrice']?.toStringAsFixed(2) ?? '0.00'}\nTrạng thái: $currentStatus",
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Thông tin khách hàng:", style: TextStyle(fontWeight: FontWeight.bold)),
                          Text("SĐT: ${data['phone'] ?? 'N/A'}"),
                          Text("Địa chỉ: ${data['address'] ?? 'N/A'}"),
                          Divider(),
                          Text("Sản phẩm:", style: TextStyle(fontWeight: FontWeight.bold)),
                          ...products.map((p) => Text("- ${p['productName']} x${p['quantity']} (\$${p['price']})")).toList(),
                          Divider(),
                          Text("Cập nhật trạng thái:", style: TextStyle(fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: _statusOptions.map((status) {
                              final isSelected = currentStatus == status;
                              return ChoiceChip(
                                label: Text(status, style: TextStyle(fontSize: 10)),
                                selected: isSelected,
                                onSelected: (selected) {
                                  if (selected) {
                                    _updateOrderStatus(order.id, status);
                                  }
                                },
                                selectedColor: Colors.blueAccent,
                                labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
