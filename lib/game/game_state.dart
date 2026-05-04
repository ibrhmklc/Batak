import 'package:batak/domain/models/bid.dart';
import 'package:batak/domain/models/card.dart';
import 'package:batak/domain/models/player.dart';
import 'package:batak/domain/models/trick.dart';
import 'game_phase.dart';

/// Immutable game state. All transitions produce a new copy via copyWith.
class GameState {
  final GamePhase phase;
  final List<Player> players;
  final PlayerPosition dealer;
  final PlayerPosition currentPlayer;
  final List<Bid> bids;
  final Bid? winningBid;
  final Suit? trumpSuit;
  final Trick? currentTrick;
  final List<Trick> completedTricks;
  final Map<Team, int> tricksWon;
  final Map<Team, int> totalScores;
  final int roundNumber;

  /// The player who won the bid (ihaleci). Controls both their own and dummy's cards.
  final PlayerPosition? declarer;

  /// The partner of the declarer whose hand is exposed (seri/dummy).
  final PlayerPosition? dummy;

  const GameState({
    this.phase = GamePhase.idle,
    this.players = const [],
    this.dealer = PlayerPosition.south,
    this.currentPlayer = PlayerPosition.south,
    this.bids = const [],
    this.winningBid,
    this.trumpSuit,
    this.currentTrick,
    this.completedTricks = const [],
    this.tricksWon = const {Team.northSouth: 0, Team.eastWest: 0},
    this.totalScores = const {Team.northSouth: 0, Team.eastWest: 0},
    this.roundNumber = 0,
    this.declarer,
    this.dummy,
  });

  GameState copyWith({
    GamePhase? phase,
    List<Player>? players,
    PlayerPosition? dealer,
    PlayerPosition? currentPlayer,
    List<Bid>? bids,
    Bid? winningBid,
    bool clearWinningBid = false,
    Suit? trumpSuit,
    bool clearTrumpSuit = false,
    Trick? currentTrick,
    bool clearCurrentTrick = false,
    List<Trick>? completedTricks,
    Map<Team, int>? tricksWon,
    Map<Team, int>? totalScores,
    int? roundNumber,
    PlayerPosition? declarer,
    bool clearDeclarer = false,
    PlayerPosition? dummy,
    bool clearDummy = false,
  }) {
    return GameState(
      phase: phase ?? this.phase,
      players: players ?? this.players,
      dealer: dealer ?? this.dealer,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      bids: bids ?? this.bids,
      winningBid: clearWinningBid ? null : (winningBid ?? this.winningBid),
      trumpSuit: clearTrumpSuit ? null : (trumpSuit ?? this.trumpSuit),
      currentTrick: clearCurrentTrick ? null : (currentTrick ?? this.currentTrick),
      completedTricks: completedTricks ?? this.completedTricks,
      tricksWon: tricksWon ?? this.tricksWon,
      totalScores: totalScores ?? this.totalScores,
      roundNumber: roundNumber ?? this.roundNumber,
      declarer: clearDeclarer ? null : (declarer ?? this.declarer),
      dummy: clearDummy ? null : (dummy ?? this.dummy),
    );
  }

  Player playerAt(PlayerPosition pos) =>
      players.firstWhere((p) => p.position == pos);

  int get highestBidValue =>
      bids.where((b) => !b.isPass).fold(0, (max, b) => b.tricks > max ? b.tricks : max);

  int get bidCount => bids.length;
  bool get biddingComplete => bids.length >= 4;

  /// Who actually controls the current turn.
  /// If it's the dummy's turn, the declarer plays instead.
  PlayerPosition get effectivePlayer {
    if (currentPlayer == dummy && declarer != null) return declarer!;
    return currentPlayer;
  }

  /// Whether the human (South) controls the current turn.
  /// True if: it's South's turn normally, OR South is declarer and it's dummy's turn.
  bool get isHumanTurn {
    final effective = effectivePlayer;
    return effective == PlayerPosition.south;
  }
}
