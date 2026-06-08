import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/transaction_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class TransaksiScreen extends StatefulWidget {
  const TransaksiScreen({super.key});

  @override
  State<TransaksiScreen> createState() => _TransaksiScreenState();
}

class _TransaksiScreenState extends State<TransaksiScreen> {
  bool _isLoading = true;
  String? _error;
  List<TransactionModel> transactions = [];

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
      final result = await ApiService.getTransaksi(token);
      if (result['success'] == true) {
        final list = (result['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];
        setState(() {
          transactions = list.map((e) => TransactionModel.fromApi(e)).toList();
          _isLoading = false;
        });
      } else {
        setState(() { _error = result['message'] ?? 'Gagal memuat transaksi'; _isLoading = false; });
      }
    } catch (e) {
      setState(() { _error = 'Tidak dapat terhubung ke server'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern('id');
    final timeFmt = DateFormat('HH:mm', 'id');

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
      child: Column(
        children: [
          // Header ringkasan
          Container(
            margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${transactions.length} Transaksi',
                    style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.textSecondary)),
                GestureDetector(
                  onTap: _loadData,
                  child: Row(
                    children: [
                      const Icon(Icons.refresh, color: AppColors.accent, size: 14),
                      const SizedBox(width: 4),
                      Text('Refresh', style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.accent)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: transactions.isEmpty
                ? Center(
                    child: Text('Belum ada transaksi',
                        style: GoogleFonts.dmSans(color: AppColors.textMuted)),
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    itemCount: transactions.length,
                    itemBuilder: (context, i) {
                      final t = transactions[i];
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
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.success.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.receipt_long_rounded,
                                  size: 18, color: AppColors.success),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(t.id,
                                      style: GoogleFonts.dmSans(
                                          fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                                  const SizedBox(height: 2),
                                  Text(t.customer,
                                      style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textSecondary)),
                                  Text(t.items,
                                      style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.textMuted),
                                      maxLines: 1, overflow: TextOverflow.ellipsis),
                                  if (t.metodeBayar != null)
                                    Container(
                                      margin: const EdgeInsets.only(top: 4),
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.accent.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(t.metodeBayar!.toUpperCase(),
                                          style: GoogleFonts.dmSans(
                                              fontSize: 10, color: AppColors.accent, fontWeight: FontWeight.w600)),
                                    ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Rp ${fmt.format(t.total)}',
                                    style: GoogleFonts.dmSans(
                                        fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.accent)),
                                const SizedBox(height: 4),
                                Text(timeFmt.format(t.date),
                                    style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.textMuted)),
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(t.status,
                                      style: GoogleFonts.dmSans(
                                          fontSize: 10, color: AppColors.success, fontWeight: FontWeight.w600)),
                                ),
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