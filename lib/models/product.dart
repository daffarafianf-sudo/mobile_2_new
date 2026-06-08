class Product {
  final int? id;
  final String name;
  final int stock;
  final int price;
  final int sold;
  final String? kategori;
  final String? foto;
  final bool isAktif;

  Product({
    this.id,
    required this.name,
    required this.stock,
    required this.price,
    required this.sold,
    this.kategori,
    this.foto,
    this.isAktif = true,
  });

  /// Dari response GET /api/stok
  /// Web mengembalikan model Produk dengan relasi varians
  factory Product.fromApiStok(Map<String, dynamic> json) {
    final varians = (json['varians'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final totalStok = varians.fold<int>(0, (sum, v) => sum + ((v['stok'] ?? 0) as num).toInt());
    final hargaMin = varians.isEmpty
        ? 0
        : varians.map((v) => (v['harga'] ?? 0) as num).reduce((a, b) => a < b ? a : b).toInt();
    final totalTerjual = varians.fold<int>(0, (sum, v) => sum + ((v['terjual'] ?? 0) as num).toInt());

    return Product(
      id: json['id'],
      name: json['nama_produk'] ?? '',
      stock: json['total_stok'] ?? totalStok,
      price: json['harga_min'] ?? hargaMin,
      sold: totalTerjual,
      kategori: json['kategori'],
      foto: json['foto'],
      isAktif: json['is_aktif'] ?? true,
    );
  }

  /// Dari response GET /api/dashboard (produk_terlaris)
  factory Product.fromDashboard(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] ?? 0) as int?,
      name: json['nama_produk']?.toString() ??
          json['name']?.toString() ??
          'Produk',

      stock: (json['total_stok'] ?? 0) is num
          ? (json['total_stok'] as num).toInt()
          : 0,

      price: (json['harga_min'] ?? json['harga'] ?? 0) is num
          ? ((json['harga_min'] ?? json['harga']) as num).toInt()
          : 0,

      sold: (json['terjual'] ??
              json['total_terjual'] ??
              json['jumlah_terjual'] ??
              0) is num
          ? ((json['terjual'] ??
                  json['total_terjual'] ??
                  json['jumlah_terjual']) as num)
              .toInt()
          : 0,

      kategori: json['kategori']?.toString(),
      foto: json['foto']?.toString(),
      isAktif: json['is_aktif'] ?? true,
    );
  }
}