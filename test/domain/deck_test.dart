import 'dart:math';

import 'package:batak/domain/models/card.dart';
import 'package:batak/domain/models/deck.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Deck', () {
    test('creates a full 52-card deck', () {
      final deck = Deck();
      expect(deck.cards.length, 52);
    });

    test('contains all suits and ranks', () {
      final deck = Deck();
      for (final suit in Suit.values) {
        for (final rank in Rank.values) {
          expect(
            deck.cards.contains(BatakCard(suit, rank)),
            isTrue,
            reason: 'Missing $rank of $suit',
          );
        }
      }
    });

    test('shuffle changes card order', () {
      final deck = Deck();
      final original = List.from(deck.cards);
      deck.shuffle(Random(42));
      expect(deck.cards, isNot(orderedEquals(original)));
    });

    test('deal creates 4 hands of 13 cards each', () {
      final deck = Deck();
      deck.shuffle(Random(42));
      final hands = deck.deal(4);
      expect(hands.length, 4);
      for (final hand in hands) {
        expect(hand.length, 13);
      }
    });

    test('deal produces sorted hands', () {
      final deck = Deck();
      deck.shuffle(Random(42));
      final hands = deck.deal(4);
      for (final hand in hands) {
        for (int i = 1; i < hand.length; i++) {
          expect(
            hand[i].compareTo(hand[i - 1]),
            greaterThanOrEqualTo(0),
          );
        }
      }
    });

    test('all dealt cards are unique', () {
      final deck = Deck();
      final hands = deck.deal(4);
      final allCards = hands.expand((h) => h).toList();
      expect(allCards.length, 52);
      expect(allCards.toSet().length, 52);
    });
  });
}
