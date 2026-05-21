import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {

  static const String baseUrl =
    'http://127.0.0.1:8000/api';

  static Future login(
      String email,
      String password,
  ) async {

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

    return jsonDecode(response.body);
  }

  static Future getTransaksi(
      String token,
  ) async {

    final response = await http.get(

      Uri.parse('$baseUrl/transaksi'),

      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    return jsonDecode(response.body);
  }
}