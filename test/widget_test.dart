// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:macrolens/main.dart';
import 'package:macrolens/services/app_state.dart';

void main() {
  testWidgets('MacroLensApp renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const MacroLensApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(MacroLensApp), findsOneWidget);
  });
}
