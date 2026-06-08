import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class StokScreen extends StatefulWidget {
  const StokScreen({super.key});

  @override
  State<StokScreen> createState() => _StokScreenState();
}

class _StokScreenState extends State<StokScreen> {
  bool _isLoading = true;
  String? _error;
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final result = await ApiService.getStok(token);
      if (result['success'] == true) {
        final list = (result['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];
        setState(() {
          _products = list.map((e) => Product.fromApiStok(e)).toList();
          _isLoading = false;
        });
      } else {
        setState(() { _error = result['message'] ?? 'Gagal memuat stok'; _isLoading = false; });
      }
    } catch (e) {
      setState(() { _error = 'Tidak dapat terhubung ke server'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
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

    final fmt = NumberFormat.decimalPattern('id');
    final lowStock = _products.where((p) => p.stock < 10).length;

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.accent,
      child: Column(
        children: [
          if (lowStock > 0)
            Container(
              margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.danger.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.danger.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_rounded, color: AppColors.danger, size: 16),
                  const SizedBox(width: 8),
                  Text('$lowStock produk stok hampir habis',
                      style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.danger, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              itemCount: _products.length,
              itemBuilder: (context, i) {
                final p = _products[i];
                final isLow = p.stock < 10;
                final stockPct = (p.stock / 100).clamp(0.0, 1.0);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isLow ? AppColors.danger.withOpacity(0.4) : AppColors.border,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isLow
                                  ? AppColors.danger.withOpacity(0.15)
                                  : AppColors.accent.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              isLow ? Icons.warning_rounded : Icons.checkroom_rounded,
                              size: 18,
                              color: isLow ? AppColors.danger : AppColors.accent,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name,
                                    style: GoogleFonts.dmSans(
                                        fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                                const SizedBox(height: 2),
                                Text('Rp ${fmt.format(p.price)}',
                                    style: GoogleFonts.dmSans(
                                        fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w500)),
                                if (p.kategori != null)
                                  Text(p.kategori!,
                                      style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.textMuted)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('${p.stock}',
                                  style: GoogleFonts.playfairDisplay(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      color: isLow ? AppColors.danger : AppColors.textPrimary)),
                              Text('pcs', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.textMuted)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: stockPct,
                          minHeight: 6,
                          backgroundColor: AppColors.border,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              isLow ? AppColors.danger : AppColors.success),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(isLow ? '⚠ Perlu restock segera' : 'Stok aman',
                              style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  color: isLow ? AppColors.danger : AppColors.success,
                                  fontWeight: FontWeight.w500)),
                          Text('Terjual: ${p.sold} pcs',
                              style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.textMuted)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}