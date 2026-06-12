import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yi_english/app.dart';

void main() {
  testWidgets('App launches with bottom navigation', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: YiEnglishApp()),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('首页'), findsOneWidget);
    expect(find.text('闪卡'), findsOneWidget);
    expect(find.text('测验'), findsOneWidget);
    expect(find.text('复习'), findsOneWidget);
    expect(find.text('进度'), findsOneWidget);
  });
}
