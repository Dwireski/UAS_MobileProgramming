import 'package:flutter/material.dart';

import '../models/meal.dart';
import 'meal_card.dart';

/// Menghitung jumlah kolom grid resep sesuai lebar area agar tetap nyaman di
/// ponsel sempit, tablet, maupun layar desktop.
int responsiveMealColumns(double maxWidth) {
  if (maxWidth >= 960) return 4;
  if (maxWidth >= 620) return 3;
  if (maxWidth < 300) return 1;
  return 2;
}

/// Menghitung tinggi kartu grid agar teks tidak terpotong saat ukuran font
/// pengguna diperbesar.
double responsiveMealCardExtent(
  BuildContext context, {
  required double maxWidth,
  required int columns,
  double horizontalPadding = 40,
  double crossAxisSpacing = 12,
  double extraFooterHeight = 0,
}) {
  final available =
      (maxWidth - horizontalPadding - crossAxisSpacing * (columns - 1))
          .clamp(120.0, 1200.0);
  final cardWidth = available / columns;
  final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.5);
  final imageHeight = cardWidth * 0.92;
  final textHeight = 80 * textScale + extraFooterHeight;
  return imageHeight + textHeight;
}

/// Grid responsif berisi kartu resep, dipakai di halaman Beranda dan Jelajah.
class MealGrid extends StatelessWidget {
  const MealGrid({
    super.key,
    required this.meals,
    required this.onMealTap,
    this.heroPrefix,
    this.physics,
    this.shrinkWrap = false,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 24),
  });

  final List<Meal> meals;
  final void Function(Meal meal) onMealTap;
  final String? heroPrefix;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final columns = responsiveMealColumns(width);
        final extent = responsiveMealCardExtent(
          context,
          maxWidth: width,
          columns: columns,
        );

        return GridView.builder(
          shrinkWrap: shrinkWrap,
          physics: physics,
          padding: padding,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 14,
            crossAxisSpacing: 12,
            mainAxisExtent: extent,
          ),
          itemCount: meals.length,
          itemBuilder: (context, index) {
            final meal = meals[index];
            final tag = heroPrefix != null ? '$heroPrefix-${meal.id}' : null;
            return MealCard(
              key: ValueKey('grid-${tag ?? meal.id}'),
              meal: meal,
              heroTag: tag,
              onTap: () => onMealTap(meal),
            );
          },
        );
      },
    );
  }
}
