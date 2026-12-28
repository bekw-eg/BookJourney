import 'journey_intro.dart';
import 'cover.dart';
import 'package:flutter/material.dart';

import 'storage.dart' if (dart.library.html) 'web_storage.dart' as storage;

part 'profile.dart';

void main() => runApp(const BookJourney());

const books = [
  (
    'Қара сөздер',
    'Абай Құнанбайұлы',
    'Адам баласына адам баласының бәрі — дос.'
  ),
  (
    'Кел, балалар, оқылық!',
    'Ыбырай Алтынсарин',
    'Оқысаңыз, балалар, шамнан шырақ жағылар.'
  ),
  (
    'Мен жастарға сенемін',
    'Мағжан Жұмабаев',
    'Арыстандай айбатты, жолбарыстай қайратты.'
  ),
  (
    'Ғылым таппай мақтанба',
    'Абай Құнанбайұлы',
    'Бес нәрседен қашық бол, бес нәрсеге асық бол.'
  ),
  (
    'Адамдық борышың',
    'Шәкәрім Құдайбердіұлы',
    'Адамдық борышың — халқыңа еңбек қыл.'
  ),
];

class BookJourney extends StatelessWidget {
  const BookJourney({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'BookJourney',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'NotoSans',
          colorScheme: ColorScheme.fromSeed(seedColor: _purple),
          scaffoldBackgroundColor: const Color(0xfffaf7ff),
        ),
        home: const Profile(),
      );
}

const _purple = Color(0xff6341ad);
const _ink = Color(0xff302455);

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

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          actions: [
            IconButton(
                tooltip: 'Шығу',
                icon: const Icon(Icons.logout),
                onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const Profile())))
          ],
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          title: Row(children: [
            Image.asset('assets/logo.png', width: 36, height: 36),
            const SizedBox(width: 10),
            const Flexible(
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('BookJourney',
                        style: TextStyle(
                            fontFamily: 'NotoSerif',
                            fontSize: 22,
                            letterSpacing: -.8,
                            fontWeight: FontWeight.bold,
                            color: _ink))))
          ])),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Column(children: [
                        ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: CustomPaint(
                                painter: Cover(index),
                                child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                        19, 17, 19, 88),
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                const Text('КІТАП КЛУБЫ',
                                                    style: TextStyle(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        letterSpacing: 1.8,
                                                        fontSize: 11)),
                                                Text('0${index + 1}   /   05',
                                                    style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 12))
                                              ]),
                                          const SizedBox(height: 10),
                                          Text(books[index].$1,
                                              style: const TextStyle(
                                                  fontFamily: 'NotoSerif',
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 24,
                                                  height: 1.2,
                                                  color: Colors.white)),
                                          const SizedBox(height: 5),
                                          Text(books[index].$2,
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14))
                                        ])))),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                  tooltip: 'Алдыңғы кітап',
                                  onPressed: () => change(-1),
                                  icon: const Icon(Icons.arrow_back_rounded,
                                      color: _ink)),
                              Row(
                                  children: List.generate(
                                      books.length,
                                      (n) => Container(
                                          width: n == index ? 20 : 6,
                                          height: 6,
                                          margin: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                              color: n == index
                                                  ? _purple
                                                  : const Color(0xffd5cae7),
                                              borderRadius:
                                                  BorderRadius.circular(5))))),
                              IconButton(
                                  tooltip: 'Келесі кітап',
                                  onPressed: () => change(1),
                                  icon: const Icon(Icons.arrow_forward_rounded,
                                      color: _ink))
                            ]),
                        Text('«${books[index].$3}»',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontFamily: 'NotoSerif',
                                fontSize: 17,
                                height: 1.4,
                                fontWeight: FontWeight.bold,
                                color: _ink)),
                        const SizedBox(height: 14),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                  read ? Icons.bookmark : Icons.bookmark_border,
                                  size: 17,
                                  color: _purple),
                              const SizedBox(width: 5),
                              Text(read ? 'Оқылды' : 'Әлі оқылмады',
                                  style: const TextStyle(
                                      color: _purple,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13))
                            ]),
                        const SizedBox(height: 10),
                        Semantics(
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
                                  if (!cancelled)
                                    setState(() => pressed = true);
                                },
                                onTapUp: finish,
                                onTapCancel: cancel,
                                onPanStart: (_) => cancel(),
                                child: AnimatedScale(
                                  scale: pressed ? 0.94 : 1,
                                  duration: const Duration(milliseconds: 150),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: _purple,
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                    child: Center(
                                      child: Text(
                                          read
                                              ? 'Белгіні алып тастау'
                                              : 'Оқыдым',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white)),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Басылды: $taps',
                            style: const TextStyle(fontSize: 12, color: _ink)),
                        const SizedBox(height: 16),
                        Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                                'Оқылған кітаптар: $total / ${books.length}',
                                style: const TextStyle(
                                    color: _ink,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16))),
                        const SizedBox(height: 10),
                        Row(
                            children: List.generate(
                                books.length,
                                (i) => Expanded(
                                    child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        height: 10,
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 2),
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            color: (mask & (1 << i)) != 0
                                                ? _purple
                                                : const Color(0xffe6dff3)))))),
                      ]))))));
}
