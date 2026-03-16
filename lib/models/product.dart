class Product {
  final String productId;
  final String name;
  final String description;
  final double price;
  int quantity;
  final String category;
  final String imageUrl; // vẫn dùng imageUrl để giữ tương thích

  Product({
    required this.productId,
    required this.name,
    required this.description,
    required this.price,
    required this.quantity,
    required this.category,
    required this.imageUrl, // chứa base64 string
  });

  factory Product.fromFirestore(String id, Map<String, dynamic> data) {
    return Product(
      productId: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] as num).toDouble(),
      quantity: data['quantity'] ?? 1,
      category: data['category'] ?? '',
      imageUrl: data['imageBase64'] ?? '', // gán base64 vào imageUrl
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'quantity': quantity,
      'category': category,
      'imageBase64': imageUrl, // khi lưu lại thì gán imageUrl -> imageBase64
    };
  }
}
