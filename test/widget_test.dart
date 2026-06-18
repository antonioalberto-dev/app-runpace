import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:run_pace/main.dart';

void main() {
  testWidgets('RunPace exibe a tela de tracking', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: RunPaceApp()));
    await tester.pump();

    expect(find.text('RUNPACE'), findsOneWidget);
    expect(find.text('TEMPO TOTAL'), findsOneWidget);
    expect(find.text('Pace Atual'), findsOneWidget);
  });
}
