import 'dart:convert';
import 'package:http/http.dart' as http;

/// Open Food Facts API v2 ile barkod â†’ Ã¼rÃ¼n adÄ± Ã§Ã¶zÃ¼mlemesi.
/// Ãœcretsiz, API key gerektirmez.
/// Docs: https://openfoodfacts.github.io/openfoodfacts-server/api/
class OpenFoodFactsService {
  static const _baseUrl = 'https://world.openfoodfacts.org/api/v2/product';

  static final OpenFoodFactsService instance = OpenFoodFactsService._();
  OpenFoodFactsService._();

  /// Barkod ile Ã¼rÃ¼n adÄ±nÄ± dÃ¶ndÃ¼rÃ¼r. Bulunamazsa null.
  Future<ProductInfo?> lookupBarcode(String barcode) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/$barcode?fields=product_name,product_name_en,product_name_tr,generic_name,brands',
      );
      final response = await http
          .get(
            uri,
            headers: {
              'User-Agent':
                  'Pantri/1.0 (Flutter; pantriapp@example.com)',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      // v2: status 1 = found, 0 = not found
      if ((data['status'] as int?) != 1) return null;

      final product = data['product'] as Map<String, dynamic>?;
      if (product == null) return null;

      // Ã–ncelik: TR isim â†’ genel isim â†’ EN isim â†’ marka
      final name = _firstNonEmpty([
        product['product_name_tr'] as String?,
        product['product_name'] as String?,
        product['product_name_en'] as String?,
        product['generic_name'] as String?,
        product['brands'] as String?,
      ]);

      if (name == null) return null;

      return ProductInfo(name: name, barcode: barcode);
    } catch (_) {
      return null;
    }
  }

  String? _firstNonEmpty(List<String?> candidates) {
    for (final s in candidates) {
      if (s != null && s.trim().isNotEmpty) return s.trim();
    }
    return null;
  }
}

class ProductInfo {
  final String name;
  final String barcode;

  const ProductInfo({required this.name, required this.barcode});
}
