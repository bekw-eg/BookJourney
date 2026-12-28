import 'package:flutter/material.dart';

import 'storage.dart' if (dart.library.html) 'web_storage.dart' as storage;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  int initial = 0;
  try {
    initial = await storage.load();
  } catch (_) {
    debugPrint('Оқу деректері ашылмады');
  }
  runApp(BookJourney(initial: initial));
}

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
  const BookJourney({super.key, this.initial = 0});
  final int initial;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'BookJourney',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'NotoSans',
          colorScheme: ColorScheme.fromSeed(seedColor: _teal),
          scaffoldBackgroundColor: const Color(0xfffaf7f0),
        ),
        home: HomePage(initial: initial),
      );
}

const _teal = Color(0xff216052);
const _ink = Color(0xff183d35);

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.initial = 0});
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
    storage.save(mask).catchError((Object error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Өзгеріс сақталмады')));
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        titleSpacing: 16,
        centerTitle: false,
        title: const Text('BookJourney',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(children: [
                        Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                                color: _ink,
                                borderRadius: BorderRadius.circular(20)),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Кітап клубы',
                                      style: TextStyle(
                                          color: Color(0xfff6cd89),
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  Text(books[index].$1,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 23,
                                          color: Colors.white)),
                                  Text(books[index].$2,
                                      style: const TextStyle(
                                          color: Color(0xffd5e7dc))),
                                  const SizedBox(height: 20),
                                  Text('«${books[index].$3}»',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 17,
                                          height: 1.5)),
                                ])),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                  tooltip: 'Алдыңғы кітап',
                                  onPressed: () => change(-1),
                                  icon: const Icon(Icons.chevron_left)),
                              Text('${index + 1} / ${books.length}'),
                              IconButton(
                                  tooltip: 'Келесі кітап',
                                  onPressed: () => change(1),
                                  icon: const Icon(Icons.chevron_right))
                            ]),
                        Text(read ? 'Оқылды' : 'Әлі оқылмады',
                            style: const TextStyle(
                                color: _ink, fontWeight: FontWeight.bold)),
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
                                      color: _teal,
                                      borderRadius: BorderRadius.circular(12),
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
                            style: const TextStyle(fontSize: 17, color: _ink)),
                        const SizedBox(height: 24),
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
                                        height: 14,
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 2),
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            color: (mask & (1 << i)) != 0
                                                ? _teal
                                                : const Color(0xffdeded4)))))),
                      ]))))));
}
