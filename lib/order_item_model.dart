class OrderItemRequest {
  final int productId;
  final int quantity;
  final String? observation; // opcional

  OrderItemRequest({
    required this.productId,
    required this.quantity,
    this.observation,
  });

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'quantity': quantity,
      // Nunca mandes null si el backend espera String
      'observation': observation ?? '',
    };
  }
}
