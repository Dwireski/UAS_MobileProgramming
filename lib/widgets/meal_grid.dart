import 'package:flutter/material.dart';

import '../models/meal.dart';
import 'meal_card.dart';
import 'motion_widgets.dart';

/// Grid dua kolom berisi kartu resep dengan animasi masuk bertahap,
/// dipakai pada halaman Beranda dan Jelajah.
class MealGrid extends StatelessWidget {
  const MealGrid({
    super.key,
    required this.meals,
    required this.onMealTap,
    this.heroPrefix,
    this.physics,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 24),
  });

  final List<Meal> meals;
  final void Function(Meal meal) onMealTap;
  final String? heroPrefix;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: physics,
      padding: padding,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 12,
        childAspectRatio: 0.74,
      ),
      itemCount: meals.length,
      itemBuilder: (context, index) {
        final meal = meals[index];
        final tag = heroPrefix != null ? '$heroPrefix-${meal.id}' : null;
        return StaggeredEntrance(
          key: ValueKey('grid-${tag ?? meal.id}'),
          delay: Duration(milliseconds: 35 * (index % 8)),
          child: MealCard(
            meal: meal,
            heroTag: tag,
            onTap: () => onMealTap(meal),
          ),
        );
      },
    );
  }
}
