import 'package:batak/domain/models/bid.dart';
import 'package:batak/domain/models/card.dart';
import 'package:batak/ai/ai_strategy.dart';
import 'package:batak/ai/card_evaluator.dart';
import 'package:batak/game/game_state.dart';

/// AI bidding strategy based on high-card points and suit distribution.
class BiddingAi implements AiStrategy {
  @override
  int decideBid(GameState state, List<BatakCard> hand) {
    final hcp = CardEvaluator.handHCP(hand);
    final bestSuit = CardEvaluator.longestSuit(hand);
    final estimated = CardEvaluator.estimatedTricks(hand, bestSuit);

    // Don't bid unless we have a reasonable hand
    if (hcp < 10 || estimated < Bid.minBid) return 0;

    final targetBid = estimated.clamp(Bid.minBid, Bid.maxBid);
    final currentHighest = state.highestBidValue;

    if (targetBid > currentHighest) return targetBid;
    return 0; // Pass if cannot outbid
  }

  /// Choose trump suit based on hand strength.
  Suit chooseTrump(List<BatakCard> hand) {
    final dist = CardEvaluator.suitDistribution(hand);

    // Score each suit as potential trump
    Suit bestSuit = Suit.spades;
    int bestScore = -1;

    for (final suit in Suit.values) {
      int score = 0;
      for (final card in hand) {
        if (card.suit == suit) {
          score += card.rank.value;
          if (card.rank == Rank.ace) score += 5;
        }
      }
      // Bonus for length
      score += dist[suit]! * 2;
      if (score > bestScore) {
        bestScore = score;
        bestSuit = suit;
      }
    }
    return bestSuit;
  }

  @override
  BatakCard decidePlay(GameState state, List<BatakCard> legalCards) {
    throw UnimplementedError('Use PlayingAi for card selection');
  }
}
