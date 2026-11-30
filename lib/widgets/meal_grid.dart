import 'package:flutter/material.dart';

import '../models/meal.dart';
import 'meal_card.dart';

/// Grid dua kolom berisi kartu resep, dipakai pada halaman Beranda, Jelajah, dan Favorit.
class MealGrid extends StatelessWidget {
  const MealGrid({
    super.key,
    required this.meals,
    required this.onMealTap,
    this.physics,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 24),
  });

  final List<Meal> meals;
  final void Function(Meal meal) onMealTap;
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
        return MealCard(meal: meal, onTap: () => onMealTap(meal));
      },
    );
  }
}
