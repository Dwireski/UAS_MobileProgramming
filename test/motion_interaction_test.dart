import 'package:dapur_dunia/models/meal.dart';
import 'package:dapur_dunia/screens/about_screen.dart';
import 'package:dapur_dunia/screens/detail_screen.dart';
import 'package:dapur_dunia/screens/favorites_screen.dart';
import 'package:dapur_dunia/screens/settings_screen.dart';
import 'package:dapur_dunia/screens/shopping_list_screen.dart';
import 'package:dapur_dunia/screens/timer_screen.dart';
import 'package:dapur_dunia/screens/welcome_screen.dart';
import 'package:dapur_dunia/state/app_state.dart';
import 'package:dapur_dunia/state/cooking_timer_controller.dart';
import 'package:dapur_dunia/theme/app_theme.dart';
import 'package:dapur_dunia/widgets/meal_grid.dart';
import 'package:dapur_dunia/widgets/meal_image.dart';
import 'package:dapur_dunia/widgets/motion_widgets.dart';
import 'package:dapur_dunia/widgets/timer_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  testWidgets('AnimatedFavoriteButton memenuhi ukuran sentuh minimal 44x44px',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Center(
            child: AnimatedFavoriteButton(
              isFavorite: true,
              padding: 6,
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    final size = tester.getSize(find.byType(AnimatedFavoriteButton));
    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
  });

  test('responsiveMealColumns menyesuaikan jumlah kolom dengan lebar layar', () {
    expect(responsiveMealColumns(280), 1);
    expect(responsiveMealColumns(390), 2);
    expect(responsiveMealColumns(700), 3);
    expect(responsiveMealColumns(1024), 4);
  });

  testWidgets('DetailScreen modal Pilih Bahan dapat dibuka dan ditutup',
      (tester) async {
    const meal = Meal(
      id: '102',
      name: 'Soto Ayam',
      thumbnail: '',
      ingredients: [Ingredient(name: 'Salt', measure: '1 tsp')],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: DetailScreen(
          title: meal.name,
          initialMeal: meal,
          loader: () async => meal,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Pilih Bahan'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih Bahan'));
    await tester.pumpAndSettle();
    expect(find.text('Tambah ke Daftar Belanja'), findsOneWidget);

    await tester.tap(find.byTooltip('Tutup pilihan bahan'));
    await tester.pumpAndSettle();
    expect(find.text('Tambah ke Daftar Belanja'), findsNothing);
  });

  testWidgets('WelcomeScreen tampil ringkas dan rapi di layar kecil',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const WelcomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dapur Dunia'), findsOneWidget);
    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.text('Buka Katalog Resep'), findsOneWidget);
    expect(find.text('Jelajahi Negara & Bahan'), findsOneWidget);

    final primarySize = tester.getSize(find.byType(FilledButton));
    final secondarySize = tester.getSize(find.byType(OutlinedButton));
    expect(primarySize.height, greaterThanOrEqualTo(44));
    expect(secondarySize.height, greaterThanOrEqualTo(44));
  });

  test('SpringCurve segmentCurve berada di [0, 1] dan berakhir di 1.0', () {
    expect(CulinaryMotion.segmentCurve.transform(0.0), 0.0);
    expect(CulinaryMotion.segmentCurve.transform(1.0), 1.0);
    expect(CulinaryMotion.tactileCurve.transform(0.0), 0.0);
    expect(CulinaryMotion.tactileCurve.transform(1.0), 1.0);
    for (var i = 1; i < 20; i++) {
      final v = CulinaryMotion.segmentCurve.transform(i / 20);
      expect(v, inInclusiveRange(0.0, 1.0));
    }
  });

  testWidgets('PressableScale kembali ke skala 1.0 lewat simulasi pegas',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: Center(
            child: PressableScale(
              child: SizedBox(width: 80, height: 48, child: Text('Tekan')),
            ),
          ),
        ),
      ),
    );

    final scaleFinder = find.descendant(
      of: find.byType(PressableScale),
      matching: find.byType(ScaleTransition),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Tekan')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final pressedScale = tester.widget<ScaleTransition>(scaleFinder).scale.value;
    expect(pressedScale, lessThan(1.0));

    await gesture.up();
    await tester.pumpAndSettle();
    final releasedScale =
        tester.widget<ScaleTransition>(scaleFinder).scale.value;
    expect(releasedScale, closeTo(1.0, 0.01));
  });

  testWidgets('MealImage menonaktifkan durasi fade saat disableAnimations aktif',
      (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: SizedBox(
              width: 120,
              height: 120,
              child: MealImage(url: 'https://example.com/meal.jpg'),
            ),
          ),
        ),
      ),
    );

    final opacity = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
    expect(opacity.duration, Duration.zero);
  });

  testWidgets('MealHero menonaktifkan HeroMode saat disableAnimations aktif',
      (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: MealHero(
              tag: 'test-hero',
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              child: SizedBox(width: 100, height: 100),
            ),
          ),
        ),
      ),
    );

    final mode = tester.widget<HeroMode>(find.byType(HeroMode));
    expect(mode.enabled, isFalse);
  });

  testWidgets('FavoritesScreen menjalankan exit animation sebelum menghapus favorit',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.load();
    const meal = Meal(
      id: 'fav-1',
      name: 'Rendang Daging',
      thumbnail: '',
      category: 'Beef',
      area: 'Malaysian',
    );
    await AppState.instance.toggleFavorite(meal);
    addTearDown(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.instance.load();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const FavoritesScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Rendang Daging'), findsOneWidget);

    await tester.tap(find.byType(AnimatedFavoriteButton));
    await tester.pump(const Duration(milliseconds: 90));
    expect(find.text('Rendang Daging'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Rendang Daging'), findsNothing);
    expect(AppState.instance.isFavorite('fav-1'), isFalse);
  });

  testWidgets('ShoppingListScreen clearBought animasi keluar lalu menghapus item',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.load();
    await AppState.instance.addManualItem('Bawang Merah');
    await AppState.instance.addManualItem('Ketumbar');
    await AppState.instance.toggleBought(AppState.instance.shoppingItems.first.id);
    addTearDown(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.instance.load();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const ShoppingListScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bawang Merah'), findsOneWidget);
    expect(find.text('Ketumbar'), findsOneWidget);

    await tester.tap(find.byTooltip('Menu daftar belanja'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus yang sudah dibeli'));
    await tester.pump(const Duration(milliseconds: 90));
    expect(find.text('Bawang Merah'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Bawang Merah'), findsNothing);
    expect(find.text('Ketumbar'), findsOneWidget);
  });

  testWidgets('DetailScreen tombol Belanja bermorfosis ke status konfirmasi',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.load();
    addTearDown(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.instance.load();
    });

    const meal = Meal(
      id: '205',
      name: 'Sate Ayam',
      thumbnail: '',
      ingredients: [Ingredient(name: 'Ayam', measure: '500 gr')],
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

    await tester.ensureVisible(find.text('Belanja'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belanja'));
    await tester.pumpAndSettle();
    expect(find.text('+1 Ditambahkan'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Belanja'), findsOneWidget);
  });

  testWidgets('TimerScreen preset memicu RollingNumber ke durasi baru',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const TimerScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('10:00'), findsOneWidget);

    await tester.tap(find.text('15 menit'));
    await tester.pumpAndSettle();
    expect(find.text('15:00'), findsOneWidget);
  });

  testWidgets('MealHero melakukan transisi shared element antar rute',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: GestureDetector(
              onTap: () => Navigator.of(context).push(
                EditorialPageRoute<void>(
                  builder: (_) => Scaffold(
                    body: MealHero(
                      tag: 'hero-1',
                      borderRadius: BorderRadius.circular(18),
                      child: const SizedBox(width: 240, height: 150),
                    ),
                  ),
                ),
              ),
              child: const MealHero(
                tag: 'hero-1',
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                child: SizedBox(width: 100, height: 100, child: Text('Kartu')),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Kartu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    expect(find.byType(ClipRRect), findsWidgets);

    await tester.pumpAndSettle();
    expect(find.byType(MealHero), findsOneWidget);
  });

  testWidgets('SettingsScreen memakai EditorialPageRoute untuk membuka halaman',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const SettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Tentang dan Perubahan Versi'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tentang dan Perubahan Versi'));
    await tester.pumpAndSettle();

    expect(find.byType(AboutScreen), findsOneWidget);
    final route = ModalRoute.of(tester.element(find.byType(AboutScreen)));
    expect(route, isA<EditorialPageRoute<void>>());
  });
}
