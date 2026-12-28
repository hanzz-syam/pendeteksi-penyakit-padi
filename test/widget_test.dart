import 'package:flutter_test/flutter_test.dart';

import 'package:klasifikasi_padi/main.dart';

void main() {
  testWidgets('PadiApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PadiApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('Penyakit Daun Padi'), findsOneWidget);
  });
}
