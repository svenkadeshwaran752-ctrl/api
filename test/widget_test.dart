import 'package:flutter_test/flutter_test.dart';
import 'package:api/main.dart';

void main() {
  testWidgets('shows observations returned by the loader', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        observationsLoader: () async => const [
          Observation(name: 'Red fox'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('iNaturalist observations'), findsOneWidget);
    expect(find.text('Red fox'), findsOneWidget);
  });
}
