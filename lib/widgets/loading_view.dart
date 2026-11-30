import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'motion_widgets.dart';

/// Tampilan kondisi Loading bernuansa editorial: kerangka shimmer hangat
/// disertai indikator putar dan pesan singkat.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message = 'Memuat data...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 220,
              child: Column(
                children: [
                  ShimmerBox(height: 14, borderRadius: 999),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: ShimmerBox(height: 54, borderRadius: 12)),
                      SizedBox(width: 10),
                      Expanded(child: ShimmerBox(height: 54, borderRadius: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: c.terracotta,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
