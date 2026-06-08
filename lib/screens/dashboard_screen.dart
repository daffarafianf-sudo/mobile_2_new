import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = true;
  String? _error;
  double _penjualanHariIni = 0;
  List<Product> _produkTerlaris = [];
  String _token = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('token') ?? '';
      final result = await ApiService.getDashboard(_token);
      if (result['success'] == true) {
        setState(() {
          _penjualanHariIni = (result['penjualan_hari_ini'] ?? 0).toDouble();
          final list = (result['produk_terlaris'] as List?)?.cast<Map<String, dynamic>>() ?? [];
          _produkTerlaris = list.map((e) => Product.fromDashboard(e)).toList();
          _isLoading = false;
        });
      } else {
        setState(() { _error = result['message'] ?? 'Gagal memuat data'; _isLoading = false; });
      }
    } catch (e) {
      print('DASHBOARD ERROR: $e');

      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern('id');

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.accent));
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: AppColors.danger, size: 40),
            const SizedBox(height: 12),
            Text(_error!, style: GoogleFonts.dmSans(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.accent,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Selamat datang,\n',
                    style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.textSecondary),
                  ),
                  TextSpan(
                    text: 'Owner Kiki Hijab 👋',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Revenue card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E1500), Color(0xFF2A1E00), Color(0xFF1A1400)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.accent.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.trending_up_rounded, color: AppColors.accent, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'PENDAPATAN HARI INI',
                        style: GoogleFonts.dmSans(
                          fontSize: 11, letterSpacing: 1.5,
                          color: AppColors.accent, fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Rp ${fmt.format(_penjualanHariIni.toInt())}',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 34, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Top products header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Produk Terlaris',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Live dari server',
                  style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 14),

            if (_produkTerlaris.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Belum ada data produk terlaris',
                      style: GoogleFonts.dmSans(color: AppColors.textMuted)),
                ),
              )
            else
              ..._produkTerlaris.asMap().entries.map((entry) {
                final i = entry.key;
                final p = entry.value;
                return _ProductCard(
                  rank: i + 1,
                  name: p.name,
                  sold: p.sold,
                  price: 'Rp ${fmt.format(p.price)}',
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final int rank;
  final String name, price;
  final int sold;
  const _ProductCard({required this.rank, required this.name, required this.sold, required this.price});

  @override
  Widget build(BuildContext context) {
    final rankColors = [AppColors.accent, AppColors.textSecondary, const Color(0xFF8B6914)];
    final rankColor = rankColors[(rank - 1).clamp(0, 2)];
    final fmt = NumberFormat.decimalPattern('id');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: rankColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text('#$rank',
                style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w700, color: rankColor)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 3),
                Text('Terjual $sold pcs',
                    style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Text(price,
              style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.accent)),
        ],
      ),
    );
  }
}