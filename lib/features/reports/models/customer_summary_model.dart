class CustomerSummaryModel {
  final int id;
  final int quickPurchasesCount;
  final int detailedPurchasesCount;

  final String name;
  final String phone;

  final num totalPurchases;
  final num totalPayments;
  final num balance;

  CustomerSummaryModel({
    required this.id,
    required this.quickPurchasesCount,
    required this.detailedPurchasesCount,
    required this.name,
    required this.phone,
    required this.totalPurchases,
    required this.totalPayments,
    required this.balance,
  });

  factory CustomerSummaryModel.fromJson(Map<String, dynamic> json) {
    return CustomerSummaryModel(
      id: json['id'] ?? 0,
      quickPurchasesCount: json['quick_purchases_count'] ?? 0,
      detailedPurchasesCount: json['detailed_purchases_count'] ?? 0,

      name: json['name'] ?? '',
      phone: json['phone'] ?? '',

      totalPurchases: json['total_purchases'] ?? 0,
      totalPayments: json['total_payments'] ?? 0,
      balance: json['balance'] ?? 0,
    );
  }
}
