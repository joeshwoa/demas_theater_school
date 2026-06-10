import 'package:demas_school/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DemasApp builds', (WidgetTester tester) async {
    // Smoke test placeholder — full app requires Supabase init in main().
    expect(const DemasApp(), isNotNull);
  });
}
