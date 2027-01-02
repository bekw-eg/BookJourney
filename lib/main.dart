import 'exhibits.dart';
import 'quiz.dart';
import 'quiz_page.dart';
import 'style.dart';
import 'books.dart';
import 'journey_intro.dart';
import 'cover.dart';
import 'package:flutter/material.dart';

import 'storage.dart' if (dart.library.html) 'web_storage.dart' as storage;

part 'profile.dart';

void main() => runApp(const BookJourney());

class BookJourney extends StatelessWidget {
  const BookJourney({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'BookJourney',
        debugShowCheckedModeBanner: false,
        theme: journeyTheme,
        home: const Profile(),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.initial = 0, this.name = ''});
  final String name;
  final int initial;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;
  late int mask = widget.initial;
  bool get read => mask & (1 << index) != 0;
  int get total => List.generate(books.length, (i) => i)
      .where((i) => mask & (1 << i) != 0)
      .length;
  void change(int n) => setState(() => index = (index + n) % books.length);
  bool pressed = false;
  int taps = 0;
  bool cancelled = false;

  void cancel() {
    cancelled = true;
    if (pressed) setState(() => pressed = false);
  }

  void finish(TapUpDetails details) {
    if (cancelled) return;
    setState(() {
      pressed = false;
      taps++;
      mask ^= 1 << index;
    });
    storage.save(widget.name, mask).catchError((Object error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Өзгеріс сақталмады')));
    });
  }

  Widget _readingButton() => Semantics(
        button: true,
        child: SizedBox(
          width: 206,
          height: 56,
          child: Listener(
            onPointerDown: (_) {
              cancelled = false;
              setState(() => pressed = true);
            },
            onPointerMove: (event) {
              if (!(Offset.zero & const Size(206, 56))
                  .contains(event.localPosition)) {
                cancel();
              }
            },
            onPointerCancel: (_) => cancel(),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) {
                if (!cancelled) setState(() => pressed = true);
              },
              onTapUp: finish,
              onTapCancel: cancel,
              onPanStart: (_) => cancel(),
              child: AnimatedScale(
                scale: pressed ? 0.94 : 1,
                duration: const Duration(milliseconds: 150),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Center(
                    child: Text(read ? 'Белгіні алып тастау' : 'Оқыдым',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: violet)),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
  @override
  Widget build(BuildContext context) {
    final book = books[index];
    final quiz = quizzes[book.id];
    final small = MediaQuery.sizeOf(context).height < 730;
    final height = small ? 211.0 : 278.0;
    return Scaffold(
        body: SafeArea(
      child: Center(
          child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 490),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, small ? 10 : 20, 20, 20),
          child: Column(children: [
            Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('BookJourney',
                        style: label.copyWith(color: violet, fontSize: 13)),
                    FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Кітапхана',
                            style: label.copyWith(
                                fontSize: 32, letterSpacing: -1.4))),
                  ])),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) => const ExhibitCatalog())),
                style: TextButton.styleFrom(
                  foregroundColor: violet,
                  backgroundColor: tint,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                icon: const Icon(Icons.account_balance_rounded, size: 18),
                label: const Text('Көрме',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              RoundButton(
                  Icons.logout_rounded,
                  'Шығу',
                  () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const Profile()))),
            ]),
            SizedBox(height: small ? 14 : 26),
            GestureDetector(
              onHorizontalDragEnd: (drag) {
                final velocity = drag.primaryVelocity ?? 0;
                if (velocity.abs() > 80) change(velocity < 0 ? 1 : -1);
              },
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RoundButton(Icons.chevron_left_rounded, 'Алдыңғы кітап',
                        () => change(-1)),
                    Flexible(
                        child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            child: BookCover(index,
                                key: ValueKey(book.id), height: height))),
                    RoundButton(Icons.chevron_right_rounded, 'Келесі кітап',
                        () => change(1)),
                  ]),
            ),
            const SizedBox(height: 22),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (int i = 0; i < books.length; i++)
                AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: i == index ? 18 : 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                        color: i == index ? violet : const Color(0xffcfcedb),
                        borderRadius: BorderRadius.circular(4)))
            ]),
            SizedBox(height: small ? 12 : 20),
            Text('«${book.quote}»',
                textAlign: TextAlign.center,
                style: serif.copyWith(fontSize: small ? 17 : 20)),
            SizedBox(height: small ? 12 : 20),
            if (quiz != null) ...[
              FilledButton(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) => QuizPage(quiz: quiz))),
                child: Row(children: [
                  const Icon(Icons.auto_stories_rounded, size: 25),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        const Text('Оқыған кітабыңды тексер',
                            style: TextStyle(fontSize: 15, letterSpacing: -.3)),
                        const SizedBox(height: 3),
                        Text(
                            '${quiz.chapter}  ·  ${quiz.questions.length} сұрақ',
                            style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.normal)),
                      ])),
                  const Icon(Icons.chevron_right_rounded),
                ]),
              ),
              SizedBox(height: small ? 12 : 20),
            ],
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(
                  read ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  size: 17,
                  color: violet),
              const SizedBox(width: 4),
              Flexible(
                  child:
                      Text(read ? 'Оқылды' : 'Әлі оқылмады', style: caption)),
              const Text('   ·   ', style: caption),
              Flexible(child: Text('Басылды: $taps', style: caption)),
            ]),
            const SizedBox(height: 8),
            _readingButton(),
            SizedBox(height: small ? 16 : 26),
            Align(
                alignment: Alignment.centerLeft,
                child: Text('Оқылған кітаптар: $total / ${books.length}',
                    style: label)),
            const SizedBox(height: 9),
            Row(children: [
              for (int i = 0; i < books.length; i++)
                Expanded(
                    child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                            color: mask & (1 << i) != 0
                                ? violet
                                : const Color(0xffe3e1ee),
                            borderRadius: BorderRadius.circular(4))))
            ]),
          ]),
        ),
      )),
    ));
  }
}
