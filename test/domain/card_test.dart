import 'package:batak/domain/models/card.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BatakCard', () {
    test('equality is structural', () {
      const card1 = BatakCard(Suit.spades, Rank.ace);
      const card2 = BatakCard(Suit.spades, Rank.ace);
      expect(card1, equals(card2));
      expect(card1.hashCode, equals(card2.hashCode));
    });

    test('different cards are not equal', () {
      const card1 = BatakCard(Suit.spades, Rank.ace);
      const card2 = BatakCard(Suit.hearts, Rank.ace);
      expect(card1, isNot(equals(card2)));
    });

    test('suit symbols are correct', () {
      expect(BatakCard(Suit.spades, Rank.two).suitSymbol, '\u2660');
      expect(BatakCard(Suit.hearts, Rank.two).suitSymbol, '\u2665');
      expect(BatakCard(Suit.diamonds, Rank.two).suitSymbol, '\u2666');
      expect(BatakCard(Suit.clubs, Rank.two).suitSymbol, '\u2663');
    });

    test('compareTo sorts by suit then rank', () {
      const spadeTwo = BatakCard(Suit.spades, Rank.two);
      const spadeAce = BatakCard(Suit.spades, Rank.ace);
      const heartAce = BatakCard(Suit.hearts, Rank.ace);
      const clubAce = BatakCard(Suit.clubs, Rank.ace);

      // Same suit: lower rank first
      expect(spadeTwo.compareTo(spadeAce), lessThan(0));
      // Different suit: by index (spades=0 < hearts=1)
      expect(spadeAce.compareTo(heartAce), lessThan(0));
      // clubs=3 > hearts=1
      expect(clubAce.compareTo(heartAce), greaterThan(0));
    });

    test('shortDisplay format', () {
      const card = BatakCard(Suit.spades, Rank.ace);
      expect(card.shortDisplay, 'A\u2660');
    });
  });
}
