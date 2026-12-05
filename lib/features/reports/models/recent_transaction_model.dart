class RecentTransactionModel {
  final String type;
  final String purchaseType;
  final String customer;

  final num amount;

  final String date;

  RecentTransactionModel({
    required this.type,
    required this.purchaseType,
    required this.customer,
    required this.amount,
    required this.date,
  });

  factory RecentTransactionModel.fromJson(Map<String, dynamic> json) {
    return RecentTransactionModel(
      type: json['type'] ?? '',
      
      purchaseType: json['purchase_type'] ?? 'DETAILED',

      customer: json['customer'] ?? '',

      amount: json['amount'] ?? 0,

      date: json['date'] ?? '',
    );
  }
}
