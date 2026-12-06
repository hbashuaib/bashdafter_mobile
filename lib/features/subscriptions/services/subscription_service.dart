import '../models/subscription_model.dart';
import '../../../core/api/api_client.dart';

class SubscriptionService {
  Future<SubscriptionModel> getSubscription() async {
    final dio = await ApiClient.instance;

    final response = await dio.get('/subscriptions/my-subscription/');

    return SubscriptionModel.fromJson(response.data);
  }
}
