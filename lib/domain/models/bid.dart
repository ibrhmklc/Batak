import 'player.dart';

/// A bid made during the bidding phase.
/// tricks == 0 means "pass".
class Bid {
  final PlayerPosition bidder;
  final int tricks;

  const Bid({required this.bidder, required this.tricks});

  bool get isPass => tricks == 0;
  bool get isBid => tricks >= minBid;

  static const int minBid = 5;
  static const int maxBid = 13;
}
