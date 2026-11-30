import 'package:dapur_dunia/services/meal_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  MealApiService serviceFor(String body, [void Function(Uri)? onRequest]) {
    return MealApiService(
      client: MockClient((request) async {
        onRequest?.call(request.url);
        return http.Response(body, 200);
      }),
    );
  }

  test('fetchAreas mengambil strArea', () async {
    final s = serviceFor(
      '{"meals":[{"strArea":"Indonesian"},{"strArea":"Italian"},{"strArea":""}]}',
    );
    expect(await s.fetchAreas(), ['Indonesian', 'Italian']);
  });

  test('fetchIngredientNames mengambil strIngredient', () async {
    final s = serviceFor('{"meals":[{"strIngredient":"Chicken"}]}');
    expect(await s.fetchIngredientNames(), ['Chicken']);
  });

  test('fetchMealsByArea memakai parameter a', () async {
    late Uri url;
    final s = serviceFor(
      '{"meals":[{"idMeal":"1","strMeal":"A","strMealThumb":"t"}]}',
      (u) => url = u,
    );
    final meals = await s.fetchMealsByArea('Indonesian');
    expect(meals.single.name, 'A');
    expect(url.path, endsWith('filter.php'));
    expect(url.queryParameters['a'], 'Indonesian');
  });

  test('fetchMealsByIngredient mengganti spasi dengan garis bawah', () async {
    late Uri url;
    final s = serviceFor('{"meals":null}', (u) => url = u);
    expect(await s.fetchMealsByIngredient('  olive oil '), isEmpty);
    expect(url.queryParameters['i'], 'olive_oil');
  });

  test('meals null menjadi daftar kosong', () async {
    final s = serviceFor('{"meals":null}');
    expect(await s.fetchAreas(), isEmpty);
  });
}
