class TransactionModel {
  final String id;
  final String customer;
  final String items;
  final int total;
  final DateTime date;
  final String status;
  final String? metodeBayar;
  final double? diskon;

  TransactionModel({
    required this.id,
    required this.customer,
    required this.items,
    required this.total,
    required this.date,
    required this.status,
    this.metodeBayar,
    this.diskon,
  });

  /// Dari response GET /api/transaksi
  /// Web mengembalikan transaksis dengan details.varian.produk
  factory TransactionModel.fromApi(Map<String, dynamic> json) {
    final details = (json['details'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    // Susun ringkasan item: "Nama Produk xJumlah, ..."
    final itemsSummary = details.map((d) {
      final varian = d['varian'] as Map<String, dynamic>?;
      final produk = varian?['produk'] as Map<String, dynamic>?;
      final namaProduk = produk?['nama_produk'] ?? 'Produk';
      final warna = varian?['warna'] != null ? ' (${varian!['warna']})' : '';
      final size = varian?['size'] != null ? ' ${varian!['size']}' : '';
      final jumlah = d['jumlah'] ?? 1;
      return '$namaProduk$warna$size x$jumlah';
    }).join(', ');

    // Tentukan customer dari karyawan (nama karyawan yg buat transaksi)
    final karyawan = json['karyawan'] as Map<String, dynamic>?;
    final namaKaryawan = karyawan?['nama'] ?? 'Karyawan';

    return TransactionModel(
      id: json['kode_transaksi'] ?? 'TRX-${json['id']}',
      customer: namaKaryawan,
      items: itemsSummary.isEmpty ? 'Tidak ada item' : itemsSummary,
      total: ((json['total'] ?? 0) as num).toInt(),
      date: json['created_at'] != null
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),
      status: 'Selesai',
      metodeBayar: json['metode_bayar'],
      diskon: json['diskon'] != null ? (json['diskon'] as num).toDouble() : null,
    );
  }
}