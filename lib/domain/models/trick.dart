import 'card.dart';
import 'player.dart';

/// A single trick: up to 4 cards played, one per player.
class Trick {
  final Map<PlayerPosition, BatakCard> cards;
  final PlayerPosition leader;
  final Suit? trumpSuit;

  Trick({required this.leader, this.trumpSuit}) : cards = {};

  Trick._internal(this.cards, this.leader, this.trumpSuit);

  Trick copy() => Trick._internal(Map.from(cards), leader, trumpSuit);

  Suit? get ledSuit {
    if (cards.isEmpty) return null;
    return cards[leader]!.suit;
  }

  void playCard(PlayerPosition position, BatakCard card) {
    cards[position] = card;
  }

  bool get isComplete => cards.length == 4;

  /// Determine the winner of this trick based on led suit and trump.
  PlayerPosition determineWinner() {
    if (cards.isEmpty) throw StateError('No cards in trick');
    final led = cards[leader]!.suit;
    PlayerPosition winner = leader;
    BatakCard winningCard = cards[leader]!;

    for (final entry in cards.entries) {
      if (entry.key == leader) continue;
      final card = entry.value;
      if (_beats(card, winningCard, led)) {
        winner = entry.key;
        winningCard = card;
      }
    }
    return winner;
  }

  bool _beats(BatakCard challenger, BatakCard current, Suit led) {
    final chalIsTrump = trumpSuit != null && challenger.suit == trumpSuit;
    final currIsTrump = trumpSuit != null && current.suit == trumpSuit;

    // Trump beats non-trump
    if (chalIsTrump && !currIsTrump) return true;
    if (!chalIsTrump && currIsTrump) return false;
    // Both trump: higher rank wins
    if (chalIsTrump && currIsTrump) {
      return challenger.rank.value > current.rank.value;
    }
    // Neither is trump: must follow led suit
    if (challenger.suit == led && current.suit == led) {
      return challenger.rank.value > current.rank.value;
    }
    // Challenger followed suit, current didn't
    if (challenger.suit == led) return true;
    // Challenger didn't follow suit, can't beat
    return false;
  }
}
