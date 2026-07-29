import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class OpenFoodFactsService {
  static const String _baseUrl = 'https://world.openfoodfacts.org';

  Future<Product> getProductByBarcode(String barcode) async {
    final String cleanedBarcode = barcode.trim();
    if (cleanedBarcode.isEmpty) {
      throw Exception('Barkod numarası boş olamaz.');
    }
    final Uri uri = Uri.parse('$_baseUrl/api/v3/product/$cleanedBarcode')
        .replace(
          queryParameters: {
            'fields': [
              'code',
              'product_name',
              'product_name_tr',
              'product_name-en',
              'brands',
              'ingredients_text',
              'ingredients_text_tr',
              'ingredients-text_en',
              'image_front_url',
              'image_url',
            ].join(','),
          },
        );
    final http.Response response = await http.get(
      uri,
      headers: {
        'User-Agent': 'AGAP/1.0(graduation-project)',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 404) {
      throw Exception('Bu barkoda ait ürün bulunamadı.');
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Ürün bilgileri alınamadı'
        'Sunucu kodu:${response.statusCode}',
      );
    }
    final dynamic decodedBody = jsonDecode(utf8.decode(response.bodyBytes));
    if (decodedBody is! Map<String, dynamic>) {
      throw Exception('Sunucudan geçersiz ürün verisi geldi.');
    }
    final Map<String, dynamic>? productData =
        decodedBody['product'] as Map<String, dynamic>?;
    if (productData == null || productData.isEmpty) {
      throw Exception('Bu barkoda ait ürün bilgisi bulunamadı.');
    }
    return Product.fromJson(decodedBody, cleanedBarcode);
  }
}
