import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/app.dart';

void main() {
  testWidgets('App 啟動顯示 Splash', (WidgetTester tester) async {
    await tester.pumpWidget(const KidLearnApp());
    expect(find.text('小學堂'), findsOneWidget);
    // Splash 有 800ms 延遲與 bootstrap Future；清掉 pending timer。
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump();
  });
}
