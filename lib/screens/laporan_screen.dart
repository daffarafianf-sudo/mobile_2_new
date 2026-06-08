import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _report = [];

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
      final result = await ApiService.getLaporan(token);
      if (result['success'] == true) {
        final list = (result['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];
        setState(() {
          _report = list;
          _isLoading = false;
        });
      } else {
        setState(() { _error = result['message'] ?? 'Gagal memuat laporan'; _isLoading = false; });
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
    final totalPendapatan = _report.fold<double>(0, (sum, r) => sum + ((r['total'] ?? 0) as num).toDouble());
    final totalTrx = _report.fold<int>(0, (sum, r) => sum + ((r['transaksi'] ?? 0) as num).toInt());

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.accent,
      child: Column(
        children: [
          const SizedBox(height: 8),
          // Summary cards
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    label: 'Total Pendapatan',
                    value: 'Rp ${fmt.format(totalPendapatan.toInt())}',
                    icon: Icons.payments_outlined,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    label: 'Total Transaksi',
                    value: '$totalTrx',
                    icon: Icons.receipt_long_outlined,
                    color: const Color(0xFF58A6FF),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // List header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Penjualan per Karyawan',
                    style: GoogleFonts.playfairDisplay(
                        fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                Text('Semua waktu',
                    style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: _report.isEmpty
                ? Center(child: Text('Belum ada data laporan', style: GoogleFonts.dmSans(color: AppColors.textMuted)))
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _report.length,
                    itemBuilder: (context, i) {
                      final r = _report[i];
                      final total = (r['total'] ?? 0) as num;
                      final pct = totalPendapatan > 0 ? total / totalPendapatan : 0.0;
                      final customer = r['customer'] ?? '-';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: AppColors.accent.withOpacity(0.15),
                                  child: Text(
                                    customer.isNotEmpty ? customer[0] : '?',
                                    style: GoogleFonts.playfairDisplay(
                                        color: AppColors.accent, fontWeight: FontWeight.w700, fontSize: 16),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(customer,
                                          style: GoogleFonts.dmSans(
                                              fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                                      Text('${r['transaksi'] ?? 0} transaksi',
                                          style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textSecondary)),
                                    ],
                                  ),
                                ),
                                Text('Rp ${fmt.format(total.toInt())}',
                                    style: GoogleFonts.dmSans(
                                        fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: pct.toDouble(),
                                minHeight: 5,
                                backgroundColor: AppColors.border,
                                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text('${(pct * 100).toStringAsFixed(1)}% dari total pendapatan',
                                style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.textMuted)),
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

class _SummaryCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _SummaryCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 10),
          Text(value,
              style: GoogleFonts.playfairDisplay(
                  fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(label, style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}