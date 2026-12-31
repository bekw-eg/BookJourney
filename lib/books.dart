class Book {
  const Book(this.id, this.title, this.author, this.quote);

  final String id;
  final String title;
  final String author;
  final String quote;
}

const wordsOfWisdom = Book('abai-kara-sozder', 'Қара сөздер',
    'Абай Құнанбайұлы', 'Адам баласына адам баласының бәрі — дос.');

// The position of each book is also its bit in existing reading profiles.
const books = [
  wordsOfWisdom,
  Book('kel-balalar', 'Кел, балалар, оқылық!', 'Ыбырай Алтынсарин',
      'Оқысаңыз, балалар, шамнан шырақ жағылар.'),
  Book('zhastar', 'Мен жастарға сенемін', 'Мағжан Жұмабаев',
      'Арыстандай айбатты, жолбарыстай қайратты.'),
  Book('gylym', 'Ғылым таппай мақтанба', 'Абай Құнанбайұлы',
      'Бес нәрседен қашық бол, бес нәрсеге асық бол.'),
  Book('adamdyk-borysh', 'Адамдық борышың', 'Шәкәрім Құдайбердіұлы',
      'Адамдық борышың — халқыңа еңбек қыл.'),
];
