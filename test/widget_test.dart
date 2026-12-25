import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab2/main.dart';
import 'package:lab2/services/meal_api_service.dart';
import 'package:lab2/widgets/meal_card.dart';
import 'package:lab2/widgets/random_recipe_button.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> meal(String id, String name, {String? category}) => {
  'idMeal': id,
  'strMeal': name,
  'strMealThumb': 'https://example.com/$id.jpg',
  'strCategory': ?category,
};

Map<String, dynamic> recipe(String id, String name, {String youtube = ''}) => {
  ...meal(id, name, category: 'Beef'),
  'strArea': 'British',
  'strInstructions': 'Cook it.',
  'strIngredient1': 'Salt',
  'strMeasure1': '1 tsp',
  'strIngredient2': '',
  'strIngredient3': null,
  'strYoutube': youtube,
};

void main() {
  late List<String> requests;
  late bool offline;

  Widget app() => RecipesApp(
    api: MealApiService(
      client: MockClient((request) async {
        requests.add('${request.url.pathSegments.last}?${request.url.query}');
        if (offline) return http.Response('', 500);
        final query = request.url.queryParameters;
        final body = switch (request.url.pathSegments.last) {
          'categories.php' => {
            'categories': [
              for (final name in ['Beef', 'Dessert'])
                {
                  'idCategory': name,
                  'strCategory': name,
                  'strCategoryThumb': 'https://example.com/$name.png',
                  'strCategoryDescription': 'About $name',
                },
            ],
          },
          'filter.php' => {
            'meals': [
              meal('1', 'Beef Pie'),
              meal('2', 'Beef Stew'),
              meal('3', 'Cottage Pie'),
            ],
          },
          'search.php' => {
            'meals': query['s'] == 'pie'
                ? [
                    meal('1', 'Beef Pie', category: 'Beef'),
                    meal('9', 'Apple Pie', category: 'Dessert'),
                  ]
                : null,
          },
          'lookup.php' => {
            'meals': [
              recipe(query['i']!, 'Beef Pie', youtube: 'https://youtu.be/x'),
            ],
          },
          _ => {
            'meals': [recipe('7', 'Random Dish')],
          },
        };
        return http.Response(jsonEncode(body), 200);
      }),
    ),
  );

  setUp(() {
    requests = [];
    offline = false;
  });

  testWidgets('lists and searches categories', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Beef'), findsOneWidget);
    expect(find.text('About Dessert'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'DESS');
    await tester.pumpAndSettle();
    expect(find.text('Beef'), findsNothing);
    expect(find.text('Dessert'), findsOneWidget);
  });

  testWidgets('category, search and recipe details', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beef'));
    await tester.pumpAndSettle();
    expect(requests.last, 'filter.php?c=Beef');
    expect(find.byType(MealCard), findsNWidgets(3));

    await tester.enterText(find.byType(TextField), 'pie');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(requests.last, 'search.php?s=pie');
    expect(find.byType(MealCard), findsNWidgets(2));
    expect(find.text('Cottage Pie'), findsOneWidget);
    expect(find.text('Apple Pie'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('No meals found.'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beef Pie'));
    await tester.pumpAndSettle();
    expect(requests.last, 'lookup.php?i=1');
    expect(find.text('Cook it.', skipOffstage: false), findsOneWidget);
    expect(find.text('Salt', skipOffstage: false), findsOneWidget);
    expect(find.text('1 tsp', skipOffstage: false), findsOneWidget);
    expect(find.text('Watch on YouTube', skipOffstage: false), findsOneWidget);
  });

  testWidgets('random recipe without a YouTube link', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Random recipe of the day'));
    await tester.pumpAndSettle();
    expect(requests.last, startsWith('random.php'));
    expect(find.text('Random Dish', skipOffstage: false), findsOneWidget);
    expect(find.text('Watch on YouTube', skipOffstage: false), findsNothing);
  });

  testWidgets('random recipe from the home banner', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(RandomRecipeBanner));
    await tester.pumpAndSettle();
    expect(requests.last, startsWith('random.php'));
    expect(find.text('Random Dish', skipOffstage: false), findsOneWidget);
  });

  testWidgets('retries after an error', (tester) async {
    offline = true;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    offline = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Beef'), findsOneWidget);
  });
}
