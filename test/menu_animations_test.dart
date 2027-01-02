import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/navigation/ui/widgets/animations/animated_list_example.dart';
import 'package:news_app/navigation/ui/widgets/animations/controller_example.dart';

void main() {
  testWidgets('the list can be emptied and filled again', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AnimatedListExample())),
    );
    final remove = find.widgetWithIcon(IconButton, Icons.remove);
    await tester.tap(remove);
    await tester.pump();
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsNothing);
    expect(tester.widget<IconButton>(remove).onPressed, isNull);

    await tester.tap(find.byTooltip('Добавить новость'));
    await tester.pumpAndSettle();
    expect(find.text('Новость 1'), findsOneWidget);
  });

  testWidgets('tapping a running example starts it over', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ControllerExample(
            'Пример',
            builder: (t) => Text('${(t * 100).round()}%'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Пример'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('50%'), findsOneWidget);

    await tester.tap(find.text('Пример'));
    await tester.pump();
    expect(find.text('0%'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
  });
}
