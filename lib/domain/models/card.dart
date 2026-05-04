/// Card suit types in a standard 52-card deck.
enum Suit { spades, hearts, diamonds, clubs }

/// Card ranks with their numeric values for comparison.
enum Rank {
  two(2, '2'),
  three(3, '3'),
  four(4, '4'),
  five(5, '5'),
  six(6, '6'),
  seven(7, '7'),
  eight(8, '8'),
  nine(9, '9'),
  ten(10, '10'),
  jack(11, 'J'),
  queen(12, 'Q'),
  king(13, 'K'),
  ace(14, 'A');

  final int value;
  final String display;
  const Rank(this.value, this.display);
}

/// Immutable card value object.
class BatakCard implements Comparable<BatakCard> {
  final Suit suit;
  final Rank rank;

  const BatakCard(this.suit, this.rank);

  /// Suit sort order: spades > hearts > diamonds > clubs
  int get _suitOrder => suit.index;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BatakCard && suit == other.suit && rank == other.rank;

  @override
  int get hashCode => Object.hash(suit, rank);

  @override
  int compareTo(BatakCard other) {
    final suitCmp = _suitOrder.compareTo(other._suitOrder);
    if (suitCmp != 0) return suitCmp;
    return rank.value.compareTo(other.rank.value);
  }

  /// Unicode suit symbol.
  String get suitSymbol => switch (suit) {
        Suit.spades => '\u2660',
        Suit.hearts => '\u2665',
        Suit.diamonds => '\u2666',
        Suit.clubs => '\u2663',
      };

  /// Short display string (e.g., "A\u2660").
  String get shortDisplay => '${rank.display}${suitSymbol}';

  @override
  String toString() => '${rank.display} of ${suit.name}';
}
