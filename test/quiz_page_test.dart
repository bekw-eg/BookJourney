import 'dart:io';
import 'dart:ui' as ui;
import 'package:book_journey/books.dart';
import 'package:book_journey/main.dart';
import 'package:book_journey/quiz.dart';
import 'package:book_journey/quiz_page.dart';
import 'package:book_journey/style.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const capture = bool.fromEnvironment('QUIZ_CAPTURE');
const video = bool.fromEnvironment('QUIZ_VIDEO');

void main() {
  testWidgets('Кітапхана, жауаптар, қателерді қайталау және қайта бастау',
      (tester) async {
    final quiz = quizzes[wordsOfWisdom.id]!;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await loadAssets(tester);
    final key = GlobalKey();
    final output =
        video ? File('build/quiz.rgba').openSync(mode: FileMode.write) : null;
    addTearDown(() => output?.closeSync());

    Future<void> frame({String? name, int copies = 1}) async {
      if (!video && (!capture || name == null)) return;
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        if (name != null && capture) {
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('build/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
        }
        if (video) {
          final bytes = (await image.toByteData())!.buffer.asUint8List();
          for (int i = 0; i < copies; i++) {
            output!.writeFromSync(bytes);
          }
        }
        image.dispose();
      });
    }

    Future<void> tap(String text,
        {int motion = 11, int hold = 15, String? name}) async {
      await tester.tap(find.text(text));
      await tester.pump();
      if (video) {
        for (int i = 0; i < motion; i++) {
          await tester.pump(const Duration(microseconds: 41667));
          await frame();
        }
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await frame(name: name, copies: hold);
    }

    if (capture && !video) {
      await tester
          .pumpWidget(RepaintBoundary(key: key, child: const BookJourney()));
      await tester.pumpAndSettle();
      await frame(name: 'profile');
    }
    await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: journeyTheme,
            home: const HomePage())));
    await tester.pumpAndSettle();
    await frame(name: 'library', copies: 36);
    await tap('Оқыған кітабыңды тексер', hold: 27, name: 'first');
    for (final q in quiz.questions) {
      expect(find.text(q.question), findsOneWidget);
      final miss = q.id == 2 || q.id == 6;
      await tap(q.options[miss ? 0 : q.correctAnswer],
          hold: miss ? 32 : 17,
          name: q.id == 2
              ? 'answer'
              : q.id == 4
                  ? 'long'
                  : null);
      if (miss) {
        await tester.tap(find.text(q.options[q.correctAnswer]));
        await tester.pumpAndSettle();
        expect(find.text('Қате жауап'), findsOneWidget);
      }
      if (q == quiz.questions.last) {
        await tap('Нәтижені көру', motion: 23, hold: 40, name: 'result');
      } else {
        await tap('Келесі сұрақ');
      }
    }
    expect(find.text('75%'), findsOneWidget);
    await tap('Қателерді қайталау', hold: 24);
    for (final id in [2, 6]) {
      final q = quiz.questions.singleWhere((q) => q.id == id);
      expect(find.text(q.question), findsOneWidget);
      await tap(q.options[q.correctAnswer], hold: 22);
      if (id == 2) await tap('Келесі сұрақ');
    }
    await tap('Нәтижені көру', motion: 23, hold: 50, name: 'review');
    expect(find.text('6 / 8   ·   75%'), findsOneWidget);
    expect(find.text('2 / 2   ·   100%'), findsOneWidget);
    expect(find.text('Қателерді қайталау'), findsNothing);
    await tap('Қайта бастау', hold: 32);
    expect(find.text('Сұрақ  1 / 8'), findsOneWidget);
    expect(find.text('0 ұпай'), findsOneWidget);
    expect(
        tester
            .widget<LinearProgressIndicator>(
                find.byType(LinearProgressIndicator))
            .value,
        0);
    expect(
        tester
            .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Келесі сұрақ'))
            .onPressed,
        isNull);
    await tester.tap(find.byTooltip('Кітапханаға оралу'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Келесі кітап'));
    await tester.pumpAndSettle();
    expect(find.text('Оқыған кітабыңды тексер'), findsNothing);
  }, timeout: const Timeout(Duration(minutes: 8)));
  testWidgets('320 px: барлық жауап дұрыс болса, қайталау ұсынылмайды',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    await loadAssets(tester);
    final quiz = quizzes[wordsOfWisdom.id]!;
    await tester.pumpWidget(
        MaterialApp(theme: journeyTheme, home: QuizPage(quiz: quiz)));
    await tester.pumpAndSettle();
    for (final q in quiz.questions) {
      final answer = find.text(q.options[q.correctAnswer]);
      await tester.ensureVisible(answer);
      await tester.pumpAndSettle();
      await tester.tap(answer);
      await tester.pumpAndSettle();
      expect(find.text('Дұрыс!'), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
    }
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Қателерді қайталау'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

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
