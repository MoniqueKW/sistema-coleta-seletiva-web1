import 'package:flutter_test/flutter_test.dart';
import 'package:coleta_seletiva_front/main.dart';

void main() {
  testWidgets('Exibe a tela inicial do sistema', (WidgetTester tester) async {
    await tester.pumpWidget(const ColetaSeletivaApp());

    expect(find.text('Coleta Seletiva'), findsOneWidget);
  });
}