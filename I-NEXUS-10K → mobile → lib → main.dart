
import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';

void main() {
  testWidgets(
    'AI NEXUS 10K application loads successfully',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.text('AI NEXUS 10K'), findsWidgets);
      expect(
        find.text('Welcome to your AI world.'),
        findsOneWidget,
      );
      expect(
        find.text('Explore AI Features'),
        findsOneWidget,
      );
      expect(find.text('AI Chat'), findsOneWidget);
      expect(find.text('Voice Assistant'), findsOneWidget);
      expect(find.text('Smart Tools'), findsOneWidget);
    },
  );
}
