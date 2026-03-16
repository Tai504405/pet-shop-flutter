import 'package:cloud_firestore/cloud_firestore.dart';

class Order {
  String orderId;
  String userId;
  String productId;
  int quantity;
  double totalPrice;
  String status;
  Timestamp orderDate;

  Order({
    required this.orderId,
    required this.userId,
    required this.productId,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    required this.orderDate,
  });

  // Chuyển dữ liệu thành Map để lưu trữ vào Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'productId': productId,
      'quantity': quantity,
      'total_price': totalPrice,
      'status': status,
      'orderDate': orderDate,
    };
  }
}
