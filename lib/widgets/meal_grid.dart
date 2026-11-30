import 'package:flutter/material.dart';

import '../models/meal.dart';
import 'meal_card.dart';

/// Grid dua kolom berisi kartu resep, dipakai pada halaman Jelajah dan Favorit.
class MealGrid extends StatelessWidget {
  const MealGrid({
    super.key,
    required this.meals,
    required this.onMealTap,
    this.physics,
  });

  final List<Meal> meals;
  final void Function(Meal meal) onMealTap;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: physics,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemCount: meals.length,
      itemBuilder: (context, index) {
        final meal = meals[index];
        return MealCard(meal: meal, onTap: () => onMealTap(meal));
      },
    );
  }
}
