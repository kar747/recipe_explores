import 'package:flutter_test/flutter_test.dart';
import 'package:food_explorer/main.dart';
import 'package:food_explorer/screens/home_screen.dart';

void main() {
  testWidgets('Recipe Explorer app opens successfully',
      (WidgetTester tester) async {
    await tester.pumpWidget(const RecipeApp());

    expect(find.byType(RecipeApp), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
