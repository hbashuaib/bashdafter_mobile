import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';

class CreatePurchaseService {
  Future<int> createPurchase({
    required int customerId,
    required String notes,
    String purchaseType = 'DETAILED',
    String? purchaseDate,
    String? totalAmount,
  }) async {
    final dio = await ApiClient.instance;

    try {
      final response = await dio.post(
        '/purchases/',

        data: {
          'purchase_date':
              purchaseDate ?? DateTime.now().toIso8601String().split('T').first,

          'purchase_type': purchaseType,
          'total_amount': totalAmount,
          'notes': notes.trim(),
          'customer': customerId,
        },
      );

      return response.data['id'];
    } on DioException {
      rethrow;
    } catch (_) {
      throw Exception('Unexpected purchase creation error');
    }
  }
}
