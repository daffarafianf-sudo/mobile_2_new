class Promo {
  final String id;
  final String name;
  final int discount;
  final DateTime start;
  final DateTime end;
  String status;

  Promo({
    required this.id,
    required this.name,
    required this.discount,
    required this.start,
    required this.end,
    required this.status,
  });
}