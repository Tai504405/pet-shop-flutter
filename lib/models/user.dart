import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  String userId;
  String fullName;
  String email;
  String phone;
  String address;
  String password;  // Lưu mật khẩu (không an toàn)
  String role;  // "admin" or "user"
  Timestamp createdAt;

  User({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.password, // Lưu mật khẩu
    required this.role,
    required this.createdAt,
  });

  // Chuyển dữ liệu thành Map để lưu trữ vào Firestore
  Map<String, dynamic> toMap() {
    return {
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'password': password, // Lưu mật khẩu (không an toàn)
      'role': role,
      'createdAt': createdAt,
    };
  }
}
