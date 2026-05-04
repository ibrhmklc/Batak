import 'card.dart';

/// Player positions around the table (clockwise from South).
enum PlayerPosition { south, west, north, east }

/// Teams: North-South vs East-West.
enum Team { northSouth, eastWest }

extension PlayerPositionX on PlayerPosition {
  Team get team => switch (this) {
        PlayerPosition.south || PlayerPosition.north => Team.northSouth,
        PlayerPosition.east || PlayerPosition.west => Team.eastWest,
      };

  PlayerPosition get partner => switch (this) {
        PlayerPosition.south => PlayerPosition.north,
        PlayerPosition.north => PlayerPosition.south,
        PlayerPosition.east => PlayerPosition.west,
        PlayerPosition.west => PlayerPosition.east,
      };

  /// Clockwise next player.
  PlayerPosition get next => switch (this) {
        PlayerPosition.south => PlayerPosition.west,
        PlayerPosition.west => PlayerPosition.north,
        PlayerPosition.north => PlayerPosition.east,
        PlayerPosition.east => PlayerPosition.south,
      };

  bool get isHuman => this == PlayerPosition.south;
}

class Player {
  final PlayerPosition position;
  final String name;
  final List<BatakCard> hand;

  Player({
    required this.position,
    required this.name,
    List<BatakCard>? hand,
  }) : hand = hand ?? [];

  Player copyWith({List<BatakCard>? hand}) =>
      Player(position: position, name: name, hand: hand ?? List.from(this.hand));
}
