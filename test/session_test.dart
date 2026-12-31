import 'package:book_journey/books.dart';
import 'package:book_journey/quiz.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final quiz = quizzes[wordsOfWisdom.id]!;

  test('Кітап пен сұрақтар сәйкес келеді', () {
    expect(books.singleWhere((book) => book.id == quiz.bookId), wordsOfWisdom);
    expect(quiz.questions.length, greaterThanOrEqualTo(8));
    expect(quiz.questions.map((q) => q.id).toSet(),
        hasLength(quiz.questions.length));
    for (final q in quiz.questions) {
      expect(q.options, hasLength(4));
      expect(q.options.toSet(), hasLength(4));
      expect(q.correctAnswer, inInclusiveRange(0, 3));
    }
  });

  test('Жауапты өзгертуге немесе сұрақты өткізіп жіберуге болмайды', () {
    final session = QuizSession(quiz.questions);
    session.next();
    expect(session.index, 0);
    for (final q in quiz.questions) {
      session.answer(q.correctAnswer);
      session.answer((q.correctAnswer + 1) % 4);
      expect(session.selected, q.correctAnswer);
      expect(session.completed, session.index + 1);
      session.next();
    }
    expect(session.percent, 100);
    expect(session.canReview, isFalse);
  });

  test('Қайталауға тек қате сұрақтар кіреді, бастапқы ұпай өзгермейді', () {
    final session = QuizSession(quiz.questions);
    for (final q in quiz.questions) {
      session.answer([2, 6].contains(q.id) ? 0 : q.correctAnswer);
      session.answer(q.correctAnswer);
      session.next();
    }
    final review = session.review();
    expect(review.questions.map((q) => q.id), [2, 6]);
    for (final q in review.questions) {
      review.answer(q.correctAnswer);
      review.next();
    }
    expect(session.score, 6);
    expect(session.percent, 75);
    expect(review.score, 2);
    expect(review.percent, 100);
    expect(review.canReview, isFalse);
  });
}
