import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';

class StokScreen extends StatelessWidget {
  const StokScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = [
      Product(name: "Kemeja Flanel Premium", stock: 45, price: 189000, sold: 87),
      Product(name: "Hoodie Oversize", stock: 12, price: 249000, sold: 64),
      Product(name: "Celana Jeans Slim", stock: 78, price: 159000, sold: 51),
      Product(name: "T-Shirt Basic", stock: 3, price: 89000, sold: 120),
    ];

    final fmt = NumberFormat.decimalPattern('id');
    final lowStock = products.where((p) => p.stock < 10).length;

    return Column(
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
                const Icon(Icons.warning_rounded,
                    color: AppColors.danger, size: 16),
                const SizedBox(width: 8),
                Text(
                  '$lowStock produk stok hampir habis',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: AppColors.danger,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            itemCount: products.length,
            itemBuilder: (context, i) {
              final p = products[i];
              final isLow = p.stock < 10;
              final stockPct = (p.stock / 100).clamp(0.0, 1.0);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isLow
                        ? AppColors.danger.withOpacity(0.4)
                        : AppColors.border,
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
                            isLow
                                ? Icons.warning_rounded
                                : Icons.checkroom_rounded,
                            size: 18,
                            color: isLow ? AppColors.danger : AppColors.accent,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                style: GoogleFonts.dmSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Rp ${fmt.format(p.price)}',
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${p.stock}',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: isLow
                                    ? AppColors.danger
                                    : AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              'pcs',
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Stock bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: stockPct,
                        minHeight: 6,
                        backgroundColor: AppColors.border,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isLow ? AppColors.danger : AppColors.success,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isLow ? '⚠ Perlu restock segera' : 'Stok aman',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            color: isLow ? AppColors.danger : AppColors.success,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Terjual: ${p.sold} pcs',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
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
    );
  }
}
