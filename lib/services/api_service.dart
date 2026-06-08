import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // GANTI DENGAN IP LAPTOP ANDA
  static const String baseUrl = 'http://192.168.1.13:8000/api';

  // ── Auth ─────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Accept': 'application/json',
        },
        body: {
          'email': email,
          'password': password,
        },
      );

      print('================ LOGIN DEBUG ================');
      print('URL    : ${response.request?.url}');
      print('STATUS : ${response.statusCode}');
      print('BODY   : ${response.body}');
      print('=============================================');

      return jsonDecode(response.body);
    } catch (e) {
      print('LOGIN ERROR: $e');

      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  // ── Dashboard ────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getDashboard(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/dashboard'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    print('===== DASHBOARD =====');
    print(response.statusCode);
    print(response.body);

    return jsonDecode(response.body);
  }

  // ── Transaksi ────────────────────────────────────────────────────────────────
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

  // ── Stok ─────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getStok(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/stok'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    return jsonDecode(response.body);
  }

  // ── Laporan ──────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getLaporan(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/laporan'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    return jsonDecode(response.body);
  }

  // ── Promo List ───────────────────────────────────────────────────────────────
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

  // ── Tambah Promo ─────────────────────────────────────────────────────────────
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
        if (deskripsi != null && deskripsi.isNotEmpty)
          'deskripsi': deskripsi,
        'diskon': diskon.toString(),
        'tipe_diskon': tipeDiskon,
        'min_pembelian': minPembelian.toString(),
        'tanggal_mulai': tanggalMulai,
        'tanggal_selesai': tanggalSelesai,
      },
    );

    return jsonDecode(response.body);
  }

  // ── Approve Promo ────────────────────────────────────────────────────────────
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

  // ── Reject Promo ─────────────────────────────────────────────────────────────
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