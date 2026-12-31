import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:book_journey/journey_intro.dart';

import 'package:book_journey/main.dart';

void main() {
  testWidgets('Кітаптың ашылуы', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.reset);
    for (final family in ['NotoSerif', 'NotoSans']) {
      await (FontLoader(family)
            ..addFont(rootBundle.load('assets/$family-Bold.ttf')))
          .load();
    }
    await (FontLoader('NotoSans')
          ..addFont(rootBundle.load('assets/NotoSans-Regular.ttf')))
        .load();
    await (FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
        .load();
    final profiles = <String, int>{};
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('book_journey/reading'),
            (call) async {
      if (call.method == 'load') return profiles[call.arguments];
      profiles[call.arguments['name']] = call.arguments['mask'];
      return null;
    });
    final key = GlobalKey();
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.runAsync(() => precacheImage(
        const AssetImage('assets/steppe.png'),
        tester.element(find.byType(ScaffoldMessenger))));
    await tester
        .pumpWidget(RepaintBoundary(key: key, child: const BookJourney()));
    await tester.pumpAndSettle();
    expect(find.byType(JourneyIntro), findsNothing);
    await tester.tap(find.text('Тіркелу'));
    await tester.pumpAndSettle();
    expect(find.text('Атыңды жаз'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Егеубай');
    await tester.tap(find.text('Кітап клубына қосыл!'));
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    const export = bool.fromEnvironment('VIDEO');
    final file =
        export ? File('motion.rgba').openSync(mode: FileMode.write) : null;
    addTearDown(() => file?.closeSync());
    for (int i = 0; i < 150; i++) {
      if (i == 30) {
        await tester.tap(find.text('Тіркелу'));
        await tester.pump();
      }
      await tester.pump(const Duration(microseconds: 33333));
      if (i == 50) expect(find.byType(JourneyIntro), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (export)
        await tester.runAsync(() async {
          final image = await (key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage(pixelRatio: 3);
          final bytes =
              await image.toByteData(format: ui.ImageByteFormat.rawRgba);
          file!.writeFromSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
    }
    expect(find.text('Оқыдым'), findsOneWidget);
    await tester.tap(find.byTooltip('Шығу'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Тіркелгенсің бе? Кіру'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Егеубай');
    await tester.tap(find.text('Кіру'));
    await tester.pumpAndSettle();
    expect(find.text('Оқыдым'), findsOneWidget);
  }, timeout: const Timeout(Duration(minutes: 6)));
}
