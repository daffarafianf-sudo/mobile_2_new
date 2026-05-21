class TransactionModel {
  final String id;
  final String customer;
  final String items;
  final int total;
  final DateTime date;
  final String status;

  TransactionModel({
    required this.id,
    required this.customer,
    required this.items,
    required this.total,
    required this.date,
    required this.status,
  });
}