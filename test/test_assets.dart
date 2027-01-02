import 'package:book_journey/style.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> loadAssets(WidgetTester tester) async {
  await (FontLoader('NotoSans')
        ..addFont(rootBundle.load('assets/NotoSans-Regular.ttf'))
        ..addFont(rootBundle.load('assets/NotoSans-Bold.ttf')))
      .load();
  await (FontLoader('NotoSerif')
        ..addFont(rootBundle.load('assets/NotoSerif-Bold.ttf')))
      .load();
  await (FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
      .load();
  await tester
      .pumpWidget(MaterialApp(theme: journeyTheme, home: const SizedBox()));
  await tester.runAsync(() => precacheImage(const AssetImage(steppe),
      tester.element(find.byType(ScaffoldMessenger))));
}
