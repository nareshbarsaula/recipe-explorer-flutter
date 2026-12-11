import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saffron_table/screens/meal_detail_screen.dart';
import 'package:saffron_table/services/meal_api.dart';

void main() {
  testWidgets('copies measured ingredients from the recipe details', (
    WidgetTester tester,
  ) async {
    final clipboardCalls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      clipboardCalls.add(call);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    final api = MealApi(
      client: MockClient(
        (_) async => http.Response(
          '{"meals":[{"idMeal":"1","strMeal":"Coconut Chicken",'
          '"strMealThumb":"","strCategory":"Chicken","strArea":"Indian",'
          '"strInstructions":"Cook gently.","strIngredient1":"chicken",'
          '"strMeasure1":"1 cup","strIngredient2":"coconut milk",'
          '"strMeasure2":"2 cups"}]}',
          200,
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(
          mealId: '1',
          mealApi: api,
          isFavorite: false,
          onToggleFavorite: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Copy ingredients'));
    await tester.tap(find.text('Copy ingredients'));
    await tester.pump();

    final clipboardWrites = clipboardCalls
        .where((call) => call.method == 'Clipboard.setData')
        .toList();
    expect(clipboardWrites, hasLength(1));
    expect(
      clipboardWrites.single.arguments['text'],
      '1 cup chicken\n2 cups coconut milk',
    );
    expect(find.text('Ingredients copied to clipboard'), findsOneWidget);
  });
}
