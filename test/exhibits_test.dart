import 'dart:io';
import 'dart:ui' as ui;

import 'package:book_journey/exhibits.dart';
import 'package:book_journey/main.dart';
import 'package:book_journey/style.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_assets.dart';

const capture = bool.fromEnvironment('EXHIBIT_CAPTURE');
const video = bool.fromEnvironment('EXHIBIT_VIDEO');

void main() {
  for (final width in [320, 800]) {
    testWidgets('$width px: карта өлшемі, түсі, таңдау және жылдам басу',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width.toDouble(), 820);
      addTearDown(tester.view.reset);
      await loadAssets(tester);
      await tester.runAsync(() => precacheImage(
          const AssetImage('assets/exhibits.png'),
          tester.element(find.byType(ScaffoldMessenger))));
      final key = GlobalKey();
      final file = video
          ? File('build/exhibits-$width.rgba').openSync(mode: FileMode.write)
          : null;
      addTearDown(() => file?.closeSync());

      Future<void> shot({String? name, int copies = 1}) async {
        if (!video && !(capture && name != null)) return;
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          if (capture && name != null) {
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            File('build/exhibits-$width-$name.png')
                .writeAsBytesSync(png!.buffer.asUint8List());
          }
          if (file != null) {
            final rgba = (await image.toByteData())!.buffer.asUint8List();
            for (int i = 0; i < copies; i++) {
              file.writeFromSync(rgba);
            }
          }
          image.dispose();
        });
      }

      Finder card(int i) => find.byKey(ValueKey(exhibits[i].id));
      Finder container(int i) => find.descendant(
          of: card(i), matching: find.byType(AnimatedContainer));
      double height(int i) => tester.getSize(container(i)).height;
      BoxDecoration decoration(int i) => tester
          .widget<Container>(find
              .descendant(of: container(i), matching: find.byType(Container))
              .first)
          .decoration! as BoxDecoration;

      void verify(int? selected) {
        expect(tester.takeException(), isNull);
        for (int i = 0; i < exhibits.length; i++) {
          final open = selected == i;
          final box = tester.getRect(container(i));
          expect(box.left, greaterThanOrEqualTo(0));
          expect(box.right, lessThanOrEqualTo(width));
          expect(box.height, open ? 240 : 140);
          expect(decoration(i).borderRadius,
              BorderRadius.circular(open ? 28 : 12));
          expect(decoration(i).color,
              open ? exhibits[i].highlight : exhibits[i].background);
          expect(find.text(exhibits[i].description),
              open ? findsOneWidget : findsNothing);
          final animation = tester.widget<AnimatedContainer>(container(i));
          expect(animation.duration, const Duration(milliseconds: 400));
          expect(animation.curve, Curves.easeInOut);
        }
      }

      Future<void> tap(int i,
          {required int? selected, required String frame}) async {
        await tester.tap(find.text(exhibits[i].title));
        await tester.pump();
        for (int tick = 1; tick <= 10; tick++) {
          await tester.pump(const Duration(milliseconds: 40));
          if (tick == 5) {
            expect(height(i), closeTo(190, 0.15));
            expect(decoration(i).color,
                isNot(anyOf(exhibits[i].background, exhibits[i].highlight)));
          }
          await shot();
        }
        expect(height(i), selected == null ? 140 : 240);
        await tester.pumpAndSettle();
        verify(selected);
        await shot(name: frame, copies: 27);
      }

      await tester.pumpWidget(RepaintBoundary(
          key: key,
          child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: journeyTheme,
              home: const HomePage())));
      await tester.pumpAndSettle();
      await shot(name: 'library', copies: 24);
      await tester.tap(find.text('Көрме'));
      if (video) {
        await tester.pump();
        for (int i = 0; i < 9; i++) {
          await tester.pump(const Duration(milliseconds: 40));
          await shot();
        }
      }
      await tester.pumpAndSettle();
      verify(null);
      await shot(name: 'closed', copies: 20);
      await tap(0, selected: 0, frame: 'gold');
      await tap(1, selected: 1, frame: 'dombra');
      await tap(1, selected: null, frame: 'reset');
      await tap(2, selected: 2, frame: 'yurt');
      await tap(2, selected: null, frame: 'end');

      // Reverse the animation before the first tap has settled.
      await tester.tap(find.text(exhibits.first.title));
      await tester.pump();
      for (int i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        await shot();
      }
      expect(height(0), inExclusiveRange(140, 240));
      await tester.tap(find.text(exhibits.first.title));
      await tester.pump();
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        await shot();
      }
      await tester.pumpAndSettle();
      verify(null);
      await shot(copies: 20);
      await tester.tap(find.text('Кітапхана'));
      await tester.pumpAndSettle();
      expect(find.text('Оқыдым'), findsOneWidget);
      expect(find.text('Оқыған кітабыңды тексер'), findsOneWidget);
    }, timeout: const Timeout(Duration(minutes: 4)));
  }
}
