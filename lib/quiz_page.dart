import 'package:flutter/material.dart';

import 'books.dart';
import 'quiz.dart';
import 'style.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key, required this.quiz});
  final BookQuiz quiz;

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late QuizSession initial = QuizSession(widget.quiz.questions);
  late QuizSession round = initial;
  final scroll = ScrollController();
  bool get reviewing => round != initial;

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void changePage(VoidCallback update) {
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(update);
  }

  void restart() => changePage(() {
        initial = QuizSession(widget.quiz.questions);
        round = initial;
      });

  void select(int option) {
    setState(() => round.answer(option));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          scroll.hasClients &&
          !round.finished &&
          round.selected != null) {
        scroll.animateTo(scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 240), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final book = books.singleWhere((b) => b.id == widget.quiz.bookId);
    final compact = MediaQuery.sizeOf(context).height < 735;
    final total = round.questions.length;
    return Scaffold(
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 510, maxHeight: 930),
        child: Padding(
            padding: EdgeInsets.fromLTRB(
                20, compact ? 8 : 18, 20, compact ? 12 : 22),
            child: Column(children: [
              Row(children: [
                ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: Image.asset(steppe,
                        fit: BoxFit.cover, width: 32, height: 44)),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(book.title,
                          style:
                              label.copyWith(fontSize: 17, letterSpacing: -.4)),
                      Text(widget.quiz.chapter, style: caption),
                    ])),
                RoundButton(Icons.close_rounded, 'Кітапханаға оралу',
                    () => Navigator.pop(context)),
              ]),
              if (round.finished)
                Expanded(
                    child: _Results(
                        round: round,
                        original: reviewing ? initial : null,
                        onReview: () =>
                            changePage(() => round = round.review()),
                        onRestart: restart))
              else ...[
                SizedBox(height: compact ? 14 : 26),
                Row(children: [
                  Expanded(
                      child: Text(
                          "${reviewing ? 'Қайталау' : 'Сұрақ'}  ${round.index + 1} / $total",
                          style: label.copyWith(color: violet))),
                  const Icon(Icons.stars_rounded,
                      color: Color(0xffed9d25), size: 19),
                  const SizedBox(width: 5),
                  Text('${round.score} ұпай', style: label),
                ]),
                const SizedBox(height: 11),
                TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    tween: Tween(begin: 0, end: round.completed / total),
                    builder: (_, fraction, __) => LinearProgressIndicator(
                        semanticsLabel: 'Орындалған сұрақтар',
                        value: fraction,
                        minHeight: 7,
                        color: violet,
                        backgroundColor: const Color(0xffe3e0f2),
                        borderRadius: BorderRadius.circular(6))),
                Expanded(
                    child: SingleChildScrollView(
                  controller: scroll,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    reverseDuration: const Duration(milliseconds: 160),
                    switchInCurve: Curves.easeOutCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                            position: Tween(
                                    begin: const Offset(.06, 0),
                                    end: Offset.zero)
                                .animate(animation),
                            child: IgnorePointer(
                                ignoring:
                                    animation.status == AnimationStatus.reverse,
                                child: child))),
                    child: _QuestionView(
                        key: ValueKey(round.current.id),
                        question: round.current,
                        selected: round.selected,
                        onSelect: select,
                        compact: compact),
                  ),
                )),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: round.selected == null
                      ? null
                      : () => changePage(round.next),
                  child: Text(round.index + 1 == total
                      ? 'Нәтижені көру'
                      : 'Келесі сұрақ'),
                ),
              ]
            ])),
      ))),
    );
  }
}

const _green = Color(0xff10784f);
const _red = Color(0xffc2303e);

class _QuestionView extends StatelessWidget {
  const _QuestionView(
      {super.key,
      required this.question,
      required this.selected,
      required this.onSelect,
      required this.compact});
  final Question question;
  final int? selected;
  final ValueChanged<int> onSelect;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final correct = selected == question.correctAnswer;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(height: compact ? 20 : 32),
      Text(question.question,
          style: serif.copyWith(fontSize: compact ? 22 : 26)),
      SizedBox(height: compact ? 18 : 26),
      for (int i = 0; i < question.options.length; i++) ...[
        _Answer(
          letter: 'ABCD'[i],
          text: question.options[i],
          onTap: selected == null ? () => onSelect(i) : null,
          right: selected != null && i == question.correctAnswer,
          wrong: selected == i && !correct,
          compact: compact,
        ),
        SizedBox(height: compact ? 9 : 12),
      ],
      if (selected != null)
        Semantics(
            liveRegion: true,
            child: Padding(
                padding: const EdgeInsets.fromLTRB(2, 8, 2, 6),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(correct ? 'Дұрыс!' : 'Қате жауап',
                          style: label.copyWith(
                              color: correct ? _green : _red, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(question.explanation,
                          style: caption.copyWith(fontSize: 14, height: 1.48)),
                    ]))),
    ]);
  }
}

class _Answer extends StatelessWidget {
  const _Answer(
      {required this.letter,
      required this.text,
      required this.onTap,
      required this.right,
      required this.wrong,
      required this.compact});
  final String letter, text;
  final VoidCallback? onTap;
  final bool right, wrong, compact;

  @override
  Widget build(BuildContext context) {
    final marked = right || wrong;
    final accent = right
        ? _green
        : wrong
            ? _red
            : violet;
    const duration = Duration(milliseconds: 230);
    final radius = BorderRadius.circular(18);
    return Semantics(
        button: true,
        enabled: onTap != null,
        label: right
            ? 'Дұрыс жауап'
            : wrong
                ? 'Қате жауап'
                : null,
        child: AnimatedContainer(
            duration: duration,
            decoration: BoxDecoration(
              color: right
                  ? const Color(0xffe1f7ec)
                  : wrong
                      ? const Color(0xffffeaec)
                      : Colors.white,
              borderRadius: radius,
              border: Border.all(
                  color: marked ? accent : const Color(0xffe9e8ef),
                  width: 1.25),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x070e0927),
                    offset: Offset(0, 3),
                    blurRadius: 6)
              ],
            ),
            child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: radius,
                  onTap: onTap,
                  child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 14, vertical: compact ? 10 : 15),
                      child: Row(children: [
                        AnimatedContainer(
                          duration: duration,
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: marked ? accent : tint),
                          child: Text(letter,
                              style: label.copyWith(
                                  color: marked ? Colors.white : violet)),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                            child: Text(text,
                                style: TextStyle(
                                    fontSize: compact ? 15 : 16,
                                    height: 1.35,
                                    color: marked ? accent : ink))),
                        if (marked) ...[
                          const SizedBox(width: 6),
                          Icon(
                              right
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                              color: accent,
                              size: 22),
                        ],
                      ])),
                ))));
  }
}

class _Results extends StatelessWidget {
  const _Results(
      {required this.round,
      required this.original,
      required this.onReview,
      required this.onRestart});
  final QuizSession round;
  final QuizSession? original;
  final VoidCallback onReview, onRestart;

  @override
  Widget build(BuildContext context) {
    final percent = round.percent;
    final message = percent == 100
        ? 'Барлығы дұрыс!'
        : percent >= 75
            ? 'Жарайсың!'
            : percent >= 50
                ? 'Жақсы бастама!'
                : 'Тағы бір рет оқып көр';
    final count = round.questions.length;
    return Center(
        child: SingleChildScrollView(
            child: Column(children: [
      const SizedBox(height: 22),
      Text(original == null ? 'Викторина нәтижесі' : 'Қайталау нәтижесі',
          style: label.copyWith(color: violet)),
      const SizedBox(height: 25),
      SizedBox.square(
          dimension: 186,
          child: Stack(alignment: Alignment.center, children: [
            Positioned.fill(
                child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: percent / 100),
                    duration: const Duration(milliseconds: 850),
                    curve: Curves.easeOutCubic,
                    builder: (_, value, __) => CircularProgressIndicator(
                        value: value,
                        strokeWidth: 13,
                        strokeCap: StrokeCap.round,
                        color: violet,
                        backgroundColor: const Color(0xffe6e1f7)))),
            Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.auto_awesome_rounded,
                  color: Color(0xffe9a331), size: 24),
              Text('$percent%',
                  textScaler: TextScaler.noScaling,
                  style: label.copyWith(fontSize: 42, letterSpacing: -2)),
              Text('${round.score} / $count дұрыс',
                  textScaler: TextScaler.noScaling, style: caption),
            ]),
          ])),
      const SizedBox(height: 28),
      Text(message,
          textAlign: TextAlign.center, style: serif.copyWith(fontSize: 28)),
      const SizedBox(height: 10),
      Text(
          round.canReview
              ? 'Қате кеткен сұрақтарға қайта жауап беріп көр.'
              : 'Он жетінші сөзді жақсы меңгердің.',
          textAlign: TextAlign.center,
          style: caption.copyWith(fontSize: 15, height: 1.5)),
      const SizedBox(height: 24),
      if (original != null) ...[
        _ScoreLine('Алғашқы нәтиже', original!),
        const SizedBox(height: 8),
        _ScoreLine('Қайталау', round),
        const SizedBox(height: 24),
      ],
      if (round.canReview) ...[
        FilledButton(
            onPressed: onReview, child: const Text('Қателерді қайталау')),
        const SizedBox(height: 10),
        TextButton(onPressed: onRestart, child: const Text('Қайта бастау')),
      ] else
        FilledButton(onPressed: onRestart, child: const Text('Қайта бастау')),
    ])));
  }
}

class _ScoreLine extends StatelessWidget {
  const _ScoreLine(this.title, this.round);
  final String title;
  final QuizSession round;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Expanded(child: Text(title, style: label)),
        Text(
            '${round.score} / ${round.questions.length}   ·   ${round.percent}%',
            style: label.copyWith(color: violet)),
      ]));
}
