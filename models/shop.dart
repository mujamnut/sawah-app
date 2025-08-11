class ShopItem {
  final String id;
  final String? name;
  final String? description;
  final double? price;
  final int? stock;
  final String? imageUrl;
  final DateTime? createdAt;

  ShopItem({
    required this.id,
    this.name,
    this.description,
    this.price,
    this.stock,
    this.imageUrl,
    this.createdAt,
  });

  factory ShopItem.fromMap(Map<String, dynamic> map) {
    return ShopItem(
      id: map['id'] as String,
      name: map['name'] as String?,
      description: map['description'] as String?,
      price: map['price'] != null
          ? double.tryParse(map['price'].toString())
          : null,
      stock: map['stock'] as int?,
      imageUrl: map['image_url'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'image_url': imageUrl,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}

class ShopOrder {
  final String id;
  final String? clientId;
  final double? totalPrice;
  final String? status; // pending | shipped | completed
  final DateTime? createdAt;

  ShopOrder({
    required this.id,
    this.clientId,
    this.totalPrice,
    this.status,
    this.createdAt,
  });

  factory ShopOrder.fromMap(Map<String, dynamic> map) {
    return ShopOrder(
      id: map['id'] as String,
      clientId: map['client_id'] as String?,
      totalPrice: map['total_price'] != null
          ? double.tryParse(map['total_price'].toString())
          : null,
      status: map['status'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'client_id': clientId,
      'total_price': totalPrice,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}

class ShopOrderItem {
  final String id;
  final String? orderId;
  final String? itemId;
  final int? quantity;
  final double? subtotal;

  ShopOrderItem({
    required this.id,
    this.orderId,
    this.itemId,
    this.quantity,
    this.subtotal,
  });

  factory ShopOrderItem.fromMap(Map<String, dynamic> map) {
    return ShopOrderItem(
      id: map['id'] as String,
      orderId: map['order_id'] as String?,
      itemId: map['item_id'] as String?,
      quantity: map['quantity'] as int?,
      subtotal: map['subtotal'] != null
          ? double.tryParse(map['subtotal'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'item_id': itemId,
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }
}
