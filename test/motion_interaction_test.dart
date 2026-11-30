import 'package:dapur_dunia/models/meal.dart';
import 'package:dapur_dunia/screens/detail_screen.dart';
import 'package:dapur_dunia/state/cooking_timer_controller.dart';
import 'package:dapur_dunia/theme/app_theme.dart';
import 'package:dapur_dunia/widgets/motion_widgets.dart';
import 'package:dapur_dunia/widgets/timer_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(() {
    CookingTimerController.instance.stop();
  });

  testWidgets('AnimatedFavoriteButton memicu callback dan berganti ikon',
      (tester) async {
    var fav = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: Center(
                child: AnimatedFavoriteButton(
                  isFavorite: fav,
                  onTap: () => setState(() => fav = !fav),
                ),
              ),
            );
          },
        ),
      ),
    );

    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    await tester.tap(find.byType(AnimatedFavoriteButton));
    await tester.pumpAndSettle();
    expect(fav, isTrue);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
  });

  testWidgets('DetailScreen langkah memasak interaktif menandai selesai',
      (tester) async {
    const meal = Meal(
      id: '101',
      name: 'Nasi Goreng Kampung',
      thumbnail: '',
      category: 'Beef',
      area: 'Malaysian',
      instructions: 'Panaskan minyak.\nTumis bumbu hingga harum.',
      ingredients: [Ingredient(name: 'Beras', measure: '2 piring')],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: DetailScreen(
          title: meal.name,
          initialMeal: meal,
          loader: () async => meal,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 Langkah'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Panaskan minyak.'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Panaskan minyak.'));
    await tester.pumpAndSettle();

    expect(find.text('1/2 Selesai'), findsOneWidget);
    expect(find.byKey(const ValueKey('done')), findsOneWidget);
  });

  testWidgets('TimerBanner muncul dan menghilang halus mengikuti status timer',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: TimerBanner()),
      ),
    );

    expect(find.text('Rebus Telur'), findsNothing);

    CookingTimerController.instance.start(
      const Duration(minutes: 2),
      label: 'Rebus Telur',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Rebus Telur'), findsOneWidget);

    CookingTimerController.instance.stop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Rebus Telur'), findsNothing);
  });
}
