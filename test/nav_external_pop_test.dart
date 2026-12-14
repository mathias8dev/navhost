import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:navhost/navhost.dart';

void main() {
  for (final kind in ['page', 'sheet', 'dialog']) {
    for (final result in <String?>['selected', null]) {
      testWidgets('external $kind pop preserves result $result', (
        tester,
      ) async {
        final nav = NavController(
          initialRoute: '/',
          routes: [NavRoute('/', (p, q) => const Text('Home'))],
        );
        await tester.pumpWidget(MaterialApp(home: NavHost(navController: nav)));
        await tester.pumpAndSettle();

        const content = Text('Destination');
        final future = switch (kind) {
          'sheet' => nav.showBottomSheetWidget<String>(content),
          'dialog' => nav.showDialogWidget<String>(content),
          _ => nav.navigateWidget<String>(content),
        };
        await tester.pumpAndSettle();
        expect(find.text('Destination'), findsOneWidget);

        // Bypass NavController.pop, just like Navigator.pop from a widget.
        // In Flutter 3.44 this synchronizes the stack before Route.popped's
        // callbacks run, which must not replace the result with null.
        nav.navigator!.pop(result);
        await tester.pumpAndSettle();

        expect(await future, result);
        expect(nav.backStack.map((entry) => entry.path), ['/']);
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Destination'), findsNothing);
      });
    }
  }
}
