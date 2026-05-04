import 'package:batak/domain/models/card.dart';

/// Heuristic card and hand evaluation utilities.
class CardEvaluator {
  /// High-card points: A=4, K=3, Q=2, J=1.
  static int highCardPoints(BatakCard card) => switch (card.rank) {
        Rank.ace => 4,
        Rank.king => 3,
        Rank.queen => 2,
        Rank.jack => 1,
        _ => 0,
      };

  /// Total HCP in a hand.
  static int handHCP(List<BatakCard> hand) =>
      hand.fold(0, (sum, c) => sum + highCardPoints(c));

  /// Count cards per suit.
  static Map<Suit, int> suitDistribution(List<BatakCard> hand) {
    final dist = {for (final s in Suit.values) s: 0};
    for (final card in hand) {
      dist[card.suit] = dist[card.suit]! + 1;
    }
    return dist;
  }

  /// Find the longest suit in a hand.
  static Suit longestSuit(List<BatakCard> hand) {
    final dist = suitDistribution(hand);
    return dist.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  /// Estimate how many tricks a hand can take with a given trump suit.
  static int estimatedTricks(List<BatakCard> hand, Suit trumpSuit) {
    int tricks = 0;
    for (final card in hand) {
      if (card.suit == trumpSuit) {
        if (card.rank.value >= Rank.jack.value) tricks += 1;
      } else {
        if (card.rank == Rank.ace) tricks += 1;
        if (card.rank == Rank.king) tricks += 1;
      }
    }
    // Void suits = opportunity to trump
    final dist = suitDistribution(hand);
    for (final entry in dist.entries) {
      if (entry.key != trumpSuit && entry.value == 0) tricks += 1;
    }
    return tricks;
  }
}
