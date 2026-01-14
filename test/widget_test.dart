import 'package:flutter_test/flutter_test.dart';
import 'package:final_project/main.dart';

void main() {
  testWidgets('App loads without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    

    // نتأكد إن العنوان موجود
    expect(find.text('Daily Journal'), findsOneWidget);
  });
}