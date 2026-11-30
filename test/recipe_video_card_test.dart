import 'package:dapur_dunia/theme/app_theme.dart';
import 'package:dapur_dunia/widgets/recipe_video_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('extractYoutubeVideoId mendukung berbagai format tautan YouTube', () {
    expect(
      extractYoutubeVideoId('https://www.youtube.com/watch?v=1WDesu7bUDM'),
      '1WDesu7bUDM',
    );
    expect(
      extractYoutubeVideoId('https://youtu.be/lTjlbqGc_Y8?si=abc'),
      'lTjlbqGc_Y8',
    );
    expect(
      extractYoutubeVideoId('https://www.youtube.com/embed/eIDgcvpAvf8'),
      'eIDgcvpAvf8',
    );
    expect(
      extractYoutubeVideoId('https://www.youtube.com/shorts/N4EdUt0Ou48'),
      'N4EdUt0Ou48',
    );
    expect(extractYoutubeVideoId('https://example.com/video'), isNull);
    expect(extractYoutubeVideoId(''), isNull);
  });

  testWidgets('RecipeVideoCard menampilkan pratinjau Tap-to-Play dan fallback',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: RecipeVideoCard(
                youtubeUrl: 'https://www.youtube.com/watch?v=1WDesu7bUDM',
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Video Tutorial'), findsOneWidget);
      expect(find.text('Putar di App'), findsOneWidget);
      expect(find.text('Buka di YouTube'), findsOneWidget);
      expect(find.byTooltip('Salin tautan'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
