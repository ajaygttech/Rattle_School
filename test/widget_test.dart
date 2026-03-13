import 'package:flutter_test/flutter_test.dart';
import 'package:rook_academy_ui/main.dart';

void main() {
  testWidgets('auth screen renders by default', (WidgetTester tester) async {
    await tester.pumpWidget(const RookAcademyApp());

    expect(find.text('Featured Courses'), findsOneWidget);
    expect(find.text('Trending Mentor\'s'), findsOneWidget);
  });
}
