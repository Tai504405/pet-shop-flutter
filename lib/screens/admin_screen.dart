import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class AdminScreen extends StatefulWidget {
  @override
  _AdminScreenState createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  String category = "Mèo";
  File? _image;
  final ImagePicker _picker = ImagePicker();

  // Chọn ảnh từ gallery
  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  // Chuyển ảnh sang base64
  Future<String?> _convertImageToBase64(File image) async {
    try {
      final bytes = await image.readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      print("❌ Lỗi khi chuyển ảnh sang base64: $e");
      return null;
    }
  }

  // Thêm sản phẩm vào Firestore
  Future<void> addProduct() async {
    if (_image == null ||
        nameController.text.isEmpty ||
        descriptionController.text.isEmpty ||
        priceController.text.isEmpty ||
        quantityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ Vui lòng điền đầy đủ thông tin và chọn ảnh")),
      );
      return;
    }

    double? price = double.tryParse(priceController.text.trim());
    int? quantity = int.tryParse(quantityController.text.trim());

    if (price == null || quantity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ Giá và số lượng phải là số hợp lệ")),
      );
      return;
    }

    // Chuyển ảnh sang base64
    String? imageBase64 = await _convertImageToBase64(_image!);
    if (imageBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Lỗi chuyển ảnh, vui lòng thử lại")),
      );
      return;
    }

    // Lưu thông tin sản phẩm vào Firestore
    await FirebaseFirestore.instance.collection('products').add({
      'name': nameController.text.trim(),
      'description': descriptionController.text.trim(),
      'price': price,
      'quantity': quantity,
      'category': category,
      'imageBase64': imageBase64,
    });

    // Dọn dẹp form
    nameController.clear();
    descriptionController.clear();
    priceController.clear();
    quantityController.clear();
    setState(() {
      _image = null;
      category = "Mèo";
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("✅ Sản phẩm đã được thêm thành công!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Admin Panel")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: "Tên sản phẩm"),
            ),
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(labelText: "Mô tả sản phẩm"),
            ),
            TextField(
              controller: priceController,
              decoration: InputDecoration(labelText: "Giá"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: quantityController,
              decoration: InputDecoration(labelText: "Số lượng"),
              keyboardType: TextInputType.number,
            ),
            DropdownButton<String>(
              value: category,
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    category = value;
                  });
                }
              },
              items: const [
                DropdownMenuItem(value: "Mèo", child: Text("Mèo")),
                DropdownMenuItem(value: "Chó", child: Text("Chó")),
              ],
            ),
            SizedBox(height: 16),
            _image == null
                ? Text("⚠️ Chưa chọn ảnh")
                : Image.file(_image!, height: 120),
            ElevatedButton(
              onPressed: _pickImage,
              child: Text("📷 Chọn ảnh"),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: addProduct,
              child: Text("🛒 Thêm sản phẩm"),
            ),
          ],
        ),
      ),
    );
  }
}
