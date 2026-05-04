import 'package:batak/domain/models/card.dart';
import 'package:batak/domain/models/player.dart';
import 'package:batak/domain/services/rules_engine.dart';
import 'package:batak/game/game_notifier.dart';
import 'package:batak/game/game_phase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for the GameNotifier instance.
final gameNotifierProvider =
    StateNotifierProvider<GameNotifierAdapter, GameStateHolder>(
  (ref) => GameNotifierAdapter(),
);

/// Wrapper to make GameNotifier work with Riverpod StateNotifier.
class GameNotifierAdapter extends StateNotifier<GameStateHolder> {
  final GameNotifier _notifier = GameNotifier();

  GameNotifierAdapter() : super(GameStateHolder(_emptyState));

  static GameStateHolder get _emptyState => GameStateHolder(const GameState());

  GameNotifier get notifier => _notifier;

  void startNewMatch() {
    _notifier.startNewMatch();
    state = GameStateHolder(_notifier.state);
  }

  void startNewRound() {
    _notifier.startNewRound();
    state = GameStateHolder(_notifier.state);
  }

  String? placeBid(int tricks) {
    final result = _notifier.placeBid(tricks);
    state = GameStateHolder(_notifier.state);
    return result;
  }

  int getAiBid() => _notifier.getAiBid();

  void chooseTrump(Suit suit) {
    _notifier.chooseTrump(suit);
    state = GameStateHolder(_notifier.state);
  }

  Suit getAiTrumpChoice() => _notifier.getAiTrumpChoice();

  String? playCard(PlayerPosition position, BatakCard card) {
    final result = _notifier.playCard(position, card);
    state = GameStateHolder(_notifier.state);
    return result;
  }

  BatakCard getAiPlay() => _notifier.getAiPlay();
}

/// Simple wrapper for GameState (placeholder for Riverpod compatibility).
class GameStateHolder {
  final GameState state;
  GameStateHolder(this.state);
}

/// Re-export GameState from game package.
class GameState {
  final GamePhase phase;
  final List<dynamic> players;
  final PlayerPosition dealer;
  final PlayerPosition currentPlayer;
  final List<dynamic> bids;
  final dynamic winningBid;
  final Suit? trumpSuit;
  final dynamic currentTrick;
  final List<dynamic> completedTricks;
  final Map<Team, int> tricksWon;
  final Map<Team, int> totalScores;
  final int roundNumber;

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
  });
}
