import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // ── Auth ─────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Accept': 'application/json'},
      body: {'email': email, 'password': password},
    );
    return jsonDecode(response.body);
  }

  // ── Transaksi ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getTransaksi(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/transaksi'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return jsonDecode(response.body);
  }

  // ── Promo: ambil daftar ───────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getPromos(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/promo'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return jsonDecode(response.body);
  }

  // ── Promo: karyawan ajukan promo baru ─────────────────────────────────────────
  static Future<Map<String, dynamic>> ajukanPromo(
    String token, {
    required String namaPromo,
    String? deskripsi,
    required double diskon,
    required String tipeDiskon,
    double minPembelian = 0,
    required String tanggalMulai,
    required String tanggalSelesai,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/promo'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
      body: {
        'nama_promo': namaPromo,
        if (deskripsi != null && deskripsi.isNotEmpty) 'deskripsi': deskripsi,
        'diskon': diskon.toString(),
        'tipe_diskon': tipeDiskon,
        'min_pembelian': minPembelian.toString(),
        'tanggal_mulai': tanggalMulai,
        'tanggal_selesai': tanggalSelesai,
      },
    );
    return jsonDecode(response.body);
  }

  // ── Promo: pemilik setujui ────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> approvePromo(
      String token, int promoId) async {
    final response = await http.put(
      Uri.parse('$baseUrl/promo/$promoId/approve'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return jsonDecode(response.body);
  }

  // ── Promo: pemilik tolak ──────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> rejectPromo(
      String token, int promoId) async {
    final response = await http.put(
      Uri.parse('$baseUrl/promo/$promoId/reject'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    return jsonDecode(response.body);
  }
}