import '../models/bid.dart';
import '../models/card.dart';
import '../models/trick.dart';

/// Single source of truth for game rule validation.
class RulesEngine {
  /// Returns the list of cards a player is allowed to play.
  static List<BatakCard> legalPlays(List<BatakCard> hand, Trick trick) {
    if (hand.isEmpty) return [];
    if (trick.cards.isEmpty) return List.from(hand);

    final ledSuit = trick.ledSuit;
    if (ledSuit == null) return List.from(hand);

    final sameSuit = hand.where((c) => c.suit == ledSuit).toList();
    if (sameSuit.isNotEmpty) return sameSuit;

    return List.from(hand);
  }

  /// Validate a bid value against the current highest bid.
  /// Returns null if valid, or an error message.
  static String? validateBid(int bid, int currentHighestBid) {
    if (bid == 0) return null; // Pass is always valid
    if (bid < Bid.minBid || bid > Bid.maxBid) {
      return 'Ihale ${Bid.minBid} ile ${Bid.maxBid} arasinda olmalidir';
    }
    if (bid <= currentHighestBid) {
      return 'Ihale mevcut en yuksekten ($currentHighestBid) buyuk olmalidir';
    }
    return null;
  }
}
