class SubscriptionModel {
  final String plan;

  final bool isActive;

  final String startDate;

  final String? endDate;

  final int? daysRemaining;

  final bool isExpired;

  const SubscriptionModel({
    required this.plan,
    required this.isActive,
    required this.startDate,
    this.endDate,
    this.daysRemaining,
    required this.isExpired,
  });

  factory SubscriptionModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return SubscriptionModel(
      plan: json['plan'] ?? '',

      isActive: json['is_active'] ?? false,

      startDate: json['start_date'] ?? '',

      endDate: json['end_date'],

      daysRemaining: json['days_remaining'],

      isExpired: json['is_expired'] ?? false,
    );
  }
}