class Product {
  final String barcode;
  final String productName;
  final String brand;
  final String ingredientsText;
  final String imageUrl;

  const Product({
    required this.barcode,
    required this.productName,
    required this.brand,
    required this.ingredientsText,
    required this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json, String barcode) {
    final Map<String, dynamic> productData =
        json['product'] as Map<String, dynamic>? ?? {};

    return Product(
      barcode: barcode,
      productName: _readString(productData, [
        'product_name_tr',
        'product_name',
        'product_name_en',
      ], fallback: 'Ürün adı bulunamadı'),
      brand: _readString(productData, [
        'brands',
      ], fallback: 'Marka bilgisi bulunamadı'),
      ingredientsText: _readString(productData, [
        'ingredients_text_tr',
        'ingredients_text',
        'ingredients_text_en',
      ], fallback: 'İçindekiler bilgisi bulunamadı'),
      imageUrl: _readString(productData, ['image_front_url', 'image_url']),
    );
  }

  static String _readString(
    Map<String, dynamic> data,
    List<String> keys, {
    String fallback = '',
  }) {
    for (final String key in keys) {
      final dynamic value = data[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return fallback;
  }
}
