import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:book_journey/main.dart';

void main() {
  testWidgets('320 px: басу, ұстап тұру және басудан бас тарту',
      (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('book_journey/reading'), (call) async => null);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 650);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await (FontLoader('NotoSans')
          ..addFont(rootBundle.load('assets/NotoSans-Regular.ttf'))
          ..addFont(rootBundle.load('assets/NotoSans-Bold.ttf')))
        .load();
    await (FontLoader("NotoSerif")
          ..addFont(rootBundle.load("assets/NotoSerif-Bold.ttf")))
        .load();
    await (FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
        .load();

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.runAsync(() => precacheImage(
        const AssetImage("assets/steppe.png"),
        tester.element(find.byType(ScaffoldMessenger))));
    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: MaterialApp(
            theme: ThemeData(fontFamily: 'NotoSans'), home: const HomePage())));
    await tester.pumpAndSettle();
    final button = find.text('Оқыдым');
    final point = tester.getCenter(button);
    Future<void> shot(String name, int count, double scale) async {
      expect(tester.takeException(), isNull);
      expect(find.text('Басылды: $count'), findsOneWidget);
      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
          scale);
      if (!const bool.fromEnvironment('CAPTURE')) return;
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 3);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory('screens').createSync();
        File('screens/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    await tester.pumpAndSettle();
    await shot('start', 0, 1);
    for (int i = 0; i < 10; i++) {
      final gesture = await tester.startGesture(point);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));
      if (i == 0) await shot('held', 0, .94);
      await gesture.moveBy(const Offset(130, 0));
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();
      await shot('cancel', 0, 1);
    }
    for (int i = 1; i <= 5; i++) {
      final gesture = await tester.startGesture(point);
      if (i == 5) await tester.pump(const Duration(seconds: 1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Басылды: $i'), findsOneWidget);
      if (i == 1) await shot('one', 1, 1);
    }
    await shot('five', 5, 1);
    expect(find.text('Оқылды'), findsOneWidget);
    await tester.tap(find.byTooltip('Келесі кітап'));
    await tester.pumpAndSettle();
    expect(find.text('Әлі оқылмады'), findsOneWidget);
    await tester.tap(find.text('Оқыдым'));
    await tester.pumpAndSettle();
    expect(find.text('Оқылған кітаптар: 2 / 5'), findsOneWidget);
    await shot('next', 6, 1);
  });
}
