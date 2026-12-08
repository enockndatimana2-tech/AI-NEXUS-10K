import 'package:flutter_test/flutter_test.dart';
import 'package:ai_nexus_10k/main.dart';

void main() {
  testWidgets('AI NEXUS 10K app shows its main navigation', (tester) async {
    await tester.pumpWidget(const AINexusApp());

    expect(find.text('AI NEXUS 10K'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Chat'), findsOneWidget);
    expect(find.text('Tools'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
