import 'package:flutter_test/flutter_test.dart';
import 'package:fleekfit_app/main.dart';

void main() {
  testWidgets('FleekFit app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const FleekFitApp());
  });
}
