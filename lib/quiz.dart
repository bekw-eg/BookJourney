import 'books.dart';

class Question {
  const Question(this.id, this.question, this.options, this.correctAnswer,
      this.explanation);

  final int id;
  final String question;
  final List<String> options;
  final int correctAnswer; // Zero-based index in options.
  final String explanation;
}

class BookQuiz {
  const BookQuiz(this.bookId, this.chapter, this.questions);

  final String bookId;
  final String chapter;
  final List<Question> questions;
}

final quizzes = {
  wordsOfWisdom.id: BookQuiz(wordsOfWisdom.id, 'Он жетінші сөз', const [
    Question(
        1,
        '«Қара сөздер» кітабының авторы кім?',
        [
          'Ыбырай Алтынсарин',
          'Абай Құнанбайұлы',
          'Шәкәрім Құдайбердіұлы',
          'Мағжан Жұмабаев'
        ],
        1,
        'Абай «Қара сөздерінде» адам болу, білім мен мінез туралы ой қозғайды.'),
    Question(
        2,
        'Он жетінші сөзде кімдер таласқа түседі?',
        [
          'Ақын, Ұстаз, Шәкірт',
          'Білім, Өнер, Еңбек',
          'Ақыл, Ғылым, Сенім',
          'Қайрат, Ақыл, Жүрек'
        ],
        3,
        'Үшеуі де өз қасиетін адамға ең қажет деп санайды.'),
    Question(
        3,
        'Үшеуі дауын шешу үшін кімге жүгінеді?',
        ['Ғылымға', 'Халыққа', 'Ақынға', 'Уақытқа'],
        0,
        'Ғылым үшеуінің сөзін тыңдап, әрқайсысына баға береді.'),
    Question(
        4,
        'Қайрат өз күшін қалай сипаттайды?',
        [
          'Жақсы мен жаманды ажыратамын',
          'Біреудің қайғысын сеземін',
          'Бастаған істі аяқтауға көмектесемін',
          'Үшеуіңнің дауыңды шешемін'
        ],
        2,
        'Қайраттың айтуынша, істі соңына дейін жеткізу үшін табандылық керек.'),
    Question(
        5,
        'Ақыл адамға нені айырып танытады?',
        [
          'Пайда мен залалды',
          'Арман мен мақсатты',
          'Тіл мен дәстүрді',
          'Әдет пен салтты'
        ],
        0,
        'Ақыл адамға пайдалы істі де, зиянды істі де танытады.'),
    Question(
        6,
        'Жүрек қай қасиеттерді өзінен таратады?',
        [
          'Ептілік пен шеберлікті',
          'Күш пен төзімділікті',
          'Мейірім мен рақымды',
          'Тапқырлық пен айланы'
        ],
        2,
        'Жүрек өзгенің мұңын сезіп, адамды жақсылыққа жетелейді.'),
    Question(
        7,
        'Ғылым үшеуіне кімді басшы етуді ұсынады?',
        ['Қайратты', 'Жүректі', 'Ақылды', 'Өзін'],
        1,
        'Ғылым Жүректі басшы етуді ұсынады. Ол жамандыққа бой бермейді.'),
    Question(
        8,
        'Он жетінші сөздің негізгі ойы қандай?',
        [
          'Адамға жалғыз Ақыл жеткілікті',
          'Бәрін күшпен шешуге болады',
          'Әр қасиет өз бетінше әрекет етсін',
          'Үш қасиет бірлікте болсын'
        ],
        3,
        'Абай Ақыл мен Қайратты Жүрекке бағындырып, үшеуін бірдей ұстауға шақырады.'),
  ]),
};

class QuizSession {
  QuizSession(this.questions) : assert(questions.isNotEmpty);

  final List<Question> questions;
  final List<Question> _mistakes = [];
  int _index = 0;
  int? _selected;

  int get index => _index;
  int? get selected => _selected;
  bool get finished => index == questions.length;
  Question get current => questions[index];
  int get completed => index + (selected == null ? 0 : 1);
  int get score => completed - _mistakes.length;
  int get percent => (100 * score / questions.length).round();
  bool get canReview => finished && _mistakes.isNotEmpty;

  void answer(int option) {
    if (finished || selected != null) return;
    RangeError.checkValidIndex(option, current.options);
    _selected = option;
    if (option != current.correctAnswer) _mistakes.add(current);
  }

  void next() {
    if (selected == null) return;
    _index++;
    _selected = null;
  }

  QuizSession review() {
    if (!canReview) throw StateError('No mistakes available to review');
    return QuizSession(List.unmodifiable(_mistakes));
  }
}
