import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saffron_table/screens/home_screen.dart';
import 'package:saffron_table/services/meal_api.dart';

void main() {
  testWidgets('shows a readable API error and retries successfully', (
    WidgetTester tester,
  ) async {
    var requestCount = 0;
    final api = MealApi(
      client: MockClient((_) async {
        requestCount++;
        if (requestCount == 1) {
          return http.Response('Service unavailable', 503);
        }
        return http.Response(
          '{"categories":[{"idCategory":"1","strCategory":"Seafood",'
          '"strCategoryThumb":"","strCategoryDescription":""}]}',
          200,
        );
      }),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          mealApi: api,
          onOpenAbout: () {},
          onMealSelected: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('The recipe service is unavailable. Please try again.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Retry'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Seafood'), findsOneWidget);
    expect(requestCount, 2);
  });
}
