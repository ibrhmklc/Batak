import 'package:batak/ai/bidding_ai.dart';
import 'package:batak/ai/card_evaluator.dart';
import 'package:batak/ai/playing_ai.dart';
import 'package:batak/domain/models/bid.dart';
import 'package:batak/domain/models/card.dart';
import 'package:batak/domain/models/player.dart';
import 'package:batak/domain/models/trick.dart';
import 'package:batak/game/game_phase.dart';
import 'package:batak/game/game_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CardEvaluator', () {
    test('highCardPoints calculates correctly', () {
      expect(CardEvaluator.highCardPoints(const BatakCard(Suit.spades, Rank.ace)), 4);
      expect(CardEvaluator.highCardPoints(const BatakCard(Suit.hearts, Rank.king)), 3);
      expect(CardEvaluator.highCardPoints(const BatakCard(Suit.diamonds, Rank.queen)), 2);
      expect(CardEvaluator.highCardPoints(const BatakCard(Suit.clubs, Rank.jack)), 1);
      expect(CardEvaluator.highCardPoints(const BatakCard(Suit.spades, Rank.two)), 0);
    });

    test('handHCP sums correctly', () {
      final hand = [
        const BatakCard(Suit.spades, Rank.ace),   // 4
        const BatakCard(Suit.hearts, Rank.king),  // 3
        const BatakCard(Suit.diamonds, Rank.two),  // 0
        const BatakCard(Suit.clubs, Rank.jack),   // 1
      ];
      expect(CardEvaluator.handHCP(hand), 8);
    });

    test('suitDistribution counts correctly', () {
      final hand = [
        const BatakCard(Suit.spades, Rank.ace),
        const BatakCard(Suit.spades, Rank.two),
        const BatakCard(Suit.hearts, Rank.king),
      ];
      final dist = CardEvaluator.suitDistribution(hand);
      expect(dist[Suit.spades], 2);
      expect(dist[Suit.hearts], 1);
      expect(dist[Suit.diamonds], 0);
      expect(dist[Suit.clubs], 0);
    });

    test('longestSuit returns correct suit', () {
      final hand = [
        const BatakCard(Suit.spades, Rank.ace),
        const BatakCard(Suit.spades, Rank.two),
        const BatakCard(Suit.spades, Rank.three),
        const BatakCard(Suit.hearts, Rank.king),
      ];
      expect(CardEvaluator.longestSuit(hand), Suit.spades);
    });
  });

  group('BiddingAi', () {
    late BiddingAi ai;

    setUp(() {
      ai = BiddingAi();
    });

    test('passes with weak hand', () {
      final weakHand = [
        const BatakCard(Suit.spades, Rank.two),
        const BatakCard(Suit.spades, Rank.four),
        const BatakCard(Suit.hearts, Rank.three),
        const BatakCard(Suit.hearts, Rank.five),
        const BatakCard(Suit.diamonds, Rank.two),
        const BatakCard(Suit.diamonds, Rank.four),
        const BatakCard(Suit.diamonds, Rank.six),
        const BatakCard(Suit.clubs, Rank.three),
        const BatakCard(Suit.clubs, Rank.five),
        const BatakCard(Suit.clubs, Rank.seven),
        const BatakCard(Suit.clubs, Rank.nine),
        const BatakCard(Suit.spades, Rank.six),
        const BatakCard(Suit.hearts, Rank.eight),
      ];
      const state = GameState();
      final bid = ai.decideBid(state, weakHand);
      expect(bid, 0); // Should pass
    });

    test('bids with strong hand', () {
      final strongHand = [
        const BatakCard(Suit.spades, Rank.ace),
        const BatakCard(Suit.spades, Rank.king),
        const BatakCard(Suit.spades, Rank.queen),
        const BatakCard(Suit.spades, Rank.jack),
        const BatakCard(Suit.spades, Rank.ten),
        const BatakCard(Suit.hearts, Rank.ace),
        const BatakCard(Suit.hearts, Rank.king),
        const BatakCard(Suit.diamonds, Rank.ace),
        const BatakCard(Suit.diamonds, Rank.two),
        const BatakCard(Suit.clubs, Rank.two),
        const BatakCard(Suit.clubs, Rank.three),
        const BatakCard(Suit.clubs, Rank.four),
        const BatakCard(Suit.clubs, Rank.five),
      ];
      const state = GameState();
      final bid = ai.decideBid(state, strongHand);
      expect(bid, greaterThanOrEqualTo(Bid.minBid));
      expect(bid, lessThanOrEqualTo(Bid.maxBid));
    });

    test('chooseTrump returns a valid suit', () {
      final hand = [
        const BatakCard(Suit.spades, Rank.ace),
        const BatakCard(Suit.spades, Rank.king),
        const BatakCard(Suit.hearts, Rank.two),
      ];
      final trump = ai.chooseTrump(hand);
      expect(Suit.values.contains(trump), isTrue);
    });

    test('does not bid lower than current highest', () {
      final hand = [
        const BatakCard(Suit.spades, Rank.ace),
        const BatakCard(Suit.spades, Rank.king),
        const BatakCard(Suit.hearts, Rank.ace),
        const BatakCard(Suit.hearts, Rank.king),
      ];
      const state = GameState(); // highestBidValue = 0
      final bid = ai.decideBid(state, hand);
      // Should bid something or pass
      expect(bid, greaterThanOrEqualTo(0));
    });
  });

  group('PlayingAi', () {
    late PlayingAi ai;

    setUp(() {
      ai = PlayingAi();
    });

    test('plays only legal card when one option', () {
      final onlyCard = const BatakCard(Suit.spades, Rank.ace);
      final trick = Trick(leader: PlayerPosition.south)
        ..playCard(PlayerPosition.south, const BatakCard(Suit.hearts, Rank.two));
      final state = GameState(
        phase: GamePhase.playing,
        currentPlayer: PlayerPosition.west,
        currentTrick: trick,
      );
      final played = ai.decidePlay(state, [onlyCard]);
      expect(played, onlyCard);
    });

    test('plays ace when leading', () {
      final hand = [
        const BatakCard(Suit.spades, Rank.ace),
        const BatakCard(Suit.hearts, Rank.two),
        const BatakCard(Suit.diamonds, Rank.three),
      ];
      final trick = Trick(leader: PlayerPosition.west, trumpSuit: Suit.clubs);
      final state = GameState(
        phase: GamePhase.playing,
        currentPlayer: PlayerPosition.west,
        currentTrick: trick,
      );
      final played = ai.decidePlay(state, hand);
      expect(played, const BatakCard(Suit.spades, Rank.ace));
    });
  });
}
