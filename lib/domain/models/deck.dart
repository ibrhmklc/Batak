import 'dart:math';

import 'card.dart';

/// A standard 52-card deck with shuffle and deal operations.
class Deck {
  final List<BatakCard> cards;

  Deck() : cards = _createFullDeck();

  Deck._(this.cards);

  static List<BatakCard> _createFullDeck() {
    return [
      for (final suit in Suit.values)
        for (final rank in Rank.values) BatakCard(suit, rank),
    ];
  }

  /// Shuffle the deck in place.
  void shuffle([Random? random]) {
    cards.shuffle(random ?? Random());
  }

  /// Deal cards evenly to [playerCount] players.
  /// Returns a list of hands, each sorted by suit then rank.
  List<List<BatakCard>> deal(int playerCount) {
    assert(cards.length == 52);
    assert(52 % playerCount == 0);
    final handSize = 52 ~/ playerCount;
    return List.generate(
      playerCount,
      (i) => cards.sublist(i * handSize, (i + 1) * handSize)..sort(),
    );
  }

  /// Remaining card count.
  int get length => cards.length;

  /// Whether the deck is empty.
  bool get isEmpty => cards.isEmpty;
}
