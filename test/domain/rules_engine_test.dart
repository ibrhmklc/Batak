import 'package:batak/domain/models/card.dart';
import 'package:batak/domain/models/player.dart';
import 'package:batak/domain/models/trick.dart';
import 'package:batak/domain/services/rules_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RulesEngine', () {
    group('legalPlays', () {
      test('all cards are legal when leading a trick', () {
        final hand = [
          const BatakCard(Suit.spades, Rank.ace),
          const BatakCard(Suit.hearts, Rank.king),
          const BatakCard(Suit.diamonds, Rank.two),
        ];
        final trick = Trick(leader: PlayerPosition.south);
        final legal = RulesEngine.legalPlays(hand, trick);
        expect(legal.length, 3);
      });

      test('must follow suit when possible', () {
        final hand = [
          const BatakCard(Suit.spades, Rank.ace),
          const BatakCard(Suit.hearts, Rank.king),
          const BatakCard(Suit.hearts, Rank.two),
        ];
        final trick = Trick(leader: PlayerPosition.west)
          ..playCard(PlayerPosition.west, const BatakCard(Suit.hearts, Rank.ten));
        final legal = RulesEngine.legalPlays(hand, trick);
        expect(legal.length, 2);
        expect(legal.every((c) => c.suit == Suit.hearts), isTrue);
      });

      test('can play any card when cannot follow suit', () {
        final hand = [
          const BatakCard(Suit.spades, Rank.ace),
          const BatakCard(Suit.spades, Rank.king),
        ];
        final trick = Trick(leader: PlayerPosition.west)
          ..playCard(PlayerPosition.west, const BatakCard(Suit.hearts, Rank.ten));
        final legal = RulesEngine.legalPlays(hand, trick);
        expect(legal.length, 2);
      });

      test('empty hand returns empty list', () {
        final trick = Trick(leader: PlayerPosition.south);
        final legal = RulesEngine.legalPlays([], trick);
        expect(legal, isEmpty);
      });
    });

    group('validateBid', () {
      test('pass (0) is always valid', () {
        expect(RulesEngine.validateBid(0, 0), isNull);
        expect(RulesEngine.validateBid(0, 10), isNull);
      });

      test('valid bid is accepted', () {
        expect(RulesEngine.validateBid(5, 0), isNull);
        expect(RulesEngine.validateBid(7, 5), isNull);
        expect(RulesEngine.validateBid(13, 12), isNull);
      });

      test('bid below minimum is rejected', () {
        expect(RulesEngine.validateBid(4, 0), isNotNull);
        expect(RulesEngine.validateBid(1, 0), isNotNull);
      });

      test('bid not higher than current is rejected', () {
        expect(RulesEngine.validateBid(5, 5), isNotNull);
        expect(RulesEngine.validateBid(6, 7), isNotNull);
      });

      test('bid above maximum is rejected', () {
        expect(RulesEngine.validateBid(14, 0), isNotNull);
      });
    });
  });

  group('Trick', () {
    test('highest card of led suit wins when no trump', () {
      final trick = Trick(leader: PlayerPosition.south)
        ..playCard(PlayerPosition.south, const BatakCard(Suit.hearts, Rank.ten))
        ..playCard(PlayerPosition.west, const BatakCard(Suit.hearts, Rank.ace))
        ..playCard(PlayerPosition.north, const BatakCard(Suit.hearts, Rank.king))
        ..playCard(PlayerPosition.east, const BatakCard(Suit.diamonds, Rank.ace));
      expect(trick.determineWinner(), PlayerPosition.west);
    });

    test('trump beats non-trump', () {
      final trick = Trick(
        leader: PlayerPosition.south,
        trumpSuit: Suit.spades,
      )
        ..playCard(PlayerPosition.south, const BatakCard(Suit.hearts, Rank.ace))
        ..playCard(PlayerPosition.west, const BatakCard(Suit.hearts, Rank.king))
        ..playCard(PlayerPosition.north, const BatakCard(Suit.spades, Rank.two))
        ..playCard(PlayerPosition.east, const BatakCard(Suit.hearts, Rank.queen));
      expect(trick.determineWinner(), PlayerPosition.north);
    });

    test('higher trump beats lower trump', () {
      final trick = Trick(
        leader: PlayerPosition.south,
        trumpSuit: Suit.spades,
      )
        ..playCard(PlayerPosition.south, const BatakCard(Suit.hearts, Rank.ace))
        ..playCard(PlayerPosition.west, const BatakCard(Suit.spades, Rank.three))
        ..playCard(PlayerPosition.north, const BatakCard(Suit.spades, Rank.ace))
        ..playCard(PlayerPosition.east, const BatakCard(Suit.hearts, Rank.king));
      expect(trick.determineWinner(), PlayerPosition.north);
    });

    test('off-suit non-trump does not win', () {
      final trick = Trick(
        leader: PlayerPosition.south,
        trumpSuit: Suit.spades,
      )
        ..playCard(PlayerPosition.south, const BatakCard(Suit.hearts, Rank.ten))
        ..playCard(PlayerPosition.west, const BatakCard(Suit.diamonds, Rank.ace))
        ..playCard(PlayerPosition.north, const BatakCard(Suit.hearts, Rank.king))
        ..playCard(PlayerPosition.east, const BatakCard(Suit.clubs, Rank.ace));
      expect(trick.determineWinner(), PlayerPosition.north);
    });

    test('isComplete when 4 cards played', () {
      final trick = Trick(leader: PlayerPosition.south);
      expect(trick.isComplete, isFalse);
      trick.playCard(PlayerPosition.south, const BatakCard(Suit.spades, Rank.two));
      trick.playCard(PlayerPosition.west, const BatakCard(Suit.spades, Rank.three));
      trick.playCard(PlayerPosition.north, const BatakCard(Suit.spades, Rank.four));
      expect(trick.isComplete, isFalse);
      trick.playCard(PlayerPosition.east, const BatakCard(Suit.spades, Rank.five));
      expect(trick.isComplete, isTrue);
    });
  });
}
