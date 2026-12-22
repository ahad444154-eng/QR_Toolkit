
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_toolkit/main.dart';

void main() {
  testWidgets('QR Toolkit app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const QRToolkitApp());

    await tester.pump();

    expect(find.byType(QRToolkitApp), findsOneWidget);
  });
}
