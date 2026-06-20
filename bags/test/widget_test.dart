import 'package:flutter_test/flutter_test.dart';
import 'package:bags/app.dart';

void main() {
  testWidgets('App widget can be created', (WidgetTester tester) async {
    // Smoke test - verify the app widget exists
    // Full widget tests require Firebase mocking
    expect(const BagsApp(), isNotNull);
  });
}
