import 'package:batak/domain/models/card.dart';
import 'package:batak/domain/models/player.dart';

extension SuitX on Suit {
  String get turkishName => switch (this) {
        Suit.spades => 'Maça',
        Suit.hearts => 'Kupa',
        Suit.diamonds => 'Karo',
        Suit.clubs => 'Sinek',
      };

  bool get isRed => this == Suit.hearts || this == Suit.diamonds;
}

extension RankX on Rank {
  String get turkishName => switch (this) {
        Rank.ace => 'As',
        Rank.king => 'Papaz',
        Rank.queen => 'Kız',
        Rank.jack => 'Vale',
        _ => display,
      };
}

extension PlayerPositionXExtra on PlayerPosition {
  String get displayName => switch (this) {
        PlayerPosition.south => 'Sen',
        PlayerPosition.north => 'Ortak',
        PlayerPosition.east => 'Doğu',
        PlayerPosition.west => 'Batı',
      };
}
