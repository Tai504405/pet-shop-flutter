import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TrackOrderScreen extends StatelessWidget {
  final User? currentUser = FirebaseAuth.instance.currentUser;

  Stream<QuerySnapshot> _buildOrderStream(String role, String email) {
    if (role == 'admin') {
      return FirebaseFirestore.instance
          .collection('orders')
          .orderBy('orderDate', descending: true)
          .snapshots();
    } else {
      return FirebaseFirestore.instance
          .collection('orders')
          .where('email', isEqualTo: email)
          .orderBy('orderDate', descending: true)
          .snapshots();
    }
  }

  Future<String> _getUserRole() async {
    final userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).get();
    return userDoc.data()?['role'] ?? 'user';
  }

  // Hàm lấy màu sắc dựa trên trạng thái đơn hàng
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Đang chờ xử lý':
        return Colors.grey;
      case 'Đang xử lý':
        return Colors.blue;
      case 'Đang giao hàng':
        return Colors.orange;
      case 'Đã hoàn thành':
        return Colors.green;
      case 'Đã hủy':
        return Colors.red;
      default:
        return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _getUserRole(),
      builder: (context, roleSnapshot) {
        if (!roleSnapshot.hasData) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final role = roleSnapshot.data!;
        final email = currentUser?.email ?? '';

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
              SafeArea(
                child: Column(
                  children: [
                    // Header với nút quay lại và tiêu đề
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: Icon(Icons.arrow_back, color: Colors.white, size: 28),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                          Text(
                            "Đơn hàng của tôi",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 48), // Để cân đối với nút quay lại
                        ],
                      ),
                    ),
                    // Danh sách đơn hàng
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: _buildOrderStream(role, email),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return Center(child: CircularProgressIndicator());
                          }
                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.receipt_long,
                                    size: 80,
                                    color: Colors.grey[400],
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    "Không có đơn hàng nào.",
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          final orders = snapshot.data!.docs;

                          return ListView.builder(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            itemCount: orders.length,
                            itemBuilder: (context, index) {
                              final order = orders[index];
                              final data = order.data() as Map<String, dynamic>;
                              final productList = data['products'] as List<dynamic>?;

                              return Card(
                                elevation: 4,
                                margin: EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: ExpansionTile(
                                  title: Text(
                                    "Đơn hàng #${order.id}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(height: 4),
                                      Text(
                                        "Email: ${data['email'] ?? ''}",
                                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                                      ),
                                      Text(
                                        "Tổng tiền: \$${data['totalPrice']?.toStringAsFixed(2) ?? '0.00'}",
                                        style: TextStyle(fontSize: 14, color: Colors.redAccent),
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            "Trạng thái: ",
                                            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                                          ),
                                          Text(
                                            "${data['status']}",
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: _getStatusColor(data['status']),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        "Ngày đặt: ${(data['orderDate'] as Timestamp).toDate().toLocal().toString().substring(0, 16)}",
                                        style: TextStyle(fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                  children: [
                                    if (productList != null)
                                      ...productList.map((item) => ListTile(
                                            dense: true,
                                            title: Text(
                                              "${item['productName']}",
                                              style: TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                            subtitle: Text(
                                              "Số lượng: ${item['quantity']} - Giá: \$${item['price']}",
                                              style: TextStyle(color: Colors.grey[600]),
                                            ),
                                          )),
                                    if (role == 'admin') ...[
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Cập nhật trạng thái:",
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            SizedBox(height: 8),
                                            _StatusUpdater(orderId: order.id, currentStatus: data['status']),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Widget riêng để cập nhật trạng thái đơn hàng (cho admin)
class _StatusUpdater extends StatefulWidget {
  final String orderId;
  final String currentStatus;

  const _StatusUpdater({required this.orderId, required this.currentStatus});

  @override
  __StatusUpdaterState createState() => __StatusUpdaterState();
}

class __StatusUpdaterState extends State<_StatusUpdater> {
  bool isLoading = false;

  Future<void> _updateStatus(String newStatus) async {
    if (newStatus == widget.currentStatus) return;

    setState(() {
      isLoading = true;
    });

    try {
      await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).update({
        'status': newStatus,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Cập nhật trạng thái thành công!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Cập nhật trạng thái thất bại: $e")),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? Center(child: CircularProgressIndicator())
        : Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'Đang chờ xử lý',
              'Đang xử lý',
              'Đang giao hàng',
              'Đã hoàn thành',
              'Đã hủy',
            ].map((status) {
              bool isSelected = status == widget.currentStatus;
              return GestureDetector(
                onTap: () => _updateStatus(status),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.blueAccent : Colors.grey[200],
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          );
  }
}