import '../models/product.dart';
import '../models/promo.dart';
import '../models/transaction_model.dart';

class DummyDataService {
  static List<Product> topProducts = [
    Product(
      name: "Kemeja Flanel Premium",
      stock: 45,
      price: 189000,
      sold: 87,
    ),
    Product(
      name: "Hoodie Oversize",
      stock: 12,
      price: 249000,
      sold: 64,
    ),
  ];

  static List<Product> products = [
    Product(
      name: "T-Shirt Basic",
      stock: 3,
      price: 89000,
      sold: 120,
    ),
  ];

  static List<TransactionModel> transactions = [
    TransactionModel(
      id: "TRX-98765",
      customer: "Budi Santoso",
      items: "Hoodie Oversize x2",
      total: 498000,
      date: DateTime.now(),
      status: "Selesai",
    ),
  ];

  static List<Promo> promos = [
    Promo(
      id: "PROMO-001",
      name: "Diskon Ramadhan",
      discount: 30,
      start: DateTime.now(),
      end: DateTime.now().add(const Duration(days: 10)),
      status: "pending",
    ),
  ];
}