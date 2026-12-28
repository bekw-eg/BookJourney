import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:book_journey/journey_intro.dart';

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
    final key = GlobalKey();
    const export = bool.fromEnvironment('VIDEO');
    final file =
        export ? File('motion.rgba').openSync(mode: FileMode.write) : null;
    addTearDown(() => file?.closeSync());
    for (int i = 0; i < 150; i += export ? 1 : 49) {
      await tester.pumpWidget(RepaintBoundary(
          key: key, child: CustomPaint(painter: JourneyFrame(i / 130))));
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
  }, timeout: const Timeout(Duration(minutes: 6)));
}
