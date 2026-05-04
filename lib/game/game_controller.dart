import 'dart:async';

import 'package:batak/domain/models/card.dart';
import 'package:batak/domain/models/player.dart';
import 'package:batak/domain/services/rules_engine.dart';
import 'package:batak/game/game_notifier.dart';
import 'package:batak/game/game_phase.dart';

typedef VoidCallback = void Function();

/// Orchestrator: ties GameNotifier to timing, AI triggers, and callbacks.
class GameController {
  final GameNotifier notifier;
  final Duration aiDelay;
  final VoidCallback? onStateChanged;

  Timer? _aiTimer;

  GameController({
    required this.notifier,
    this.aiDelay = const Duration(milliseconds: 600),
    this.onStateChanged,
  });

  void startMatch() {
    notifier.startNewMatch();
    onStateChanged?.call();
    _processBidding();
  }

  void nextRound() {
    notifier.startNewRound();
    onStateChanged?.call();
    _processBidding();
  }

  /// Human places a bid.
  void humanBid(int tricks) {
    notifier.placeBid(tricks);
    onStateChanged?.call();
    _processBidding();
  }

  /// Human chooses trump suit.
  void humanChooseTrump(Suit suit) {
    notifier.chooseTrump(suit);
    onStateChanged?.call();
    _triggerAiIfNeeded();
  }

  /// Human plays a card from a specific position (own hand or dummy's hand).
  /// [fromPosition] is the seat whose card is being played.
  void humanPlayCard(BatakCard card, PlayerPosition fromPosition) {
    final state = notifier.state;
    if (state.phase != GamePhase.playing) return;

    // Current turn must be fromPosition
    if (state.currentPlayer != fromPosition) return;

    // Verify the human is allowed to control this position
    final isOwnTurn = fromPosition == PlayerPosition.south;
    final isDummyTurn =
        fromPosition == state.dummy && state.declarer == PlayerPosition.south;
    if (!isOwnTurn && !isDummyTurn) return;

    final player = state.playerAt(fromPosition);
    final legal = RulesEngine.legalPlays(player.hand, state.currentTrick!);
    if (!legal.contains(card)) return;

    notifier.playCard(fromPosition, card);
    onStateChanged?.call();
    _triggerAiIfNeeded();
  }

  /// Process AI bidding turns sequentially.
  void _processBidding() {
    _aiTimer?.cancel();
    _scheduleAiBid();
  }

  void _scheduleAiBid() {
    final state = notifier.state;
    if (state.phase != GamePhase.bidding) {
      if (state.phase == GamePhase.trumpSelection) {
        _handleTrumpSelection();
      }
      return;
    }
    if (state.currentPlayer.isHuman) return;

    _aiTimer = Timer(aiDelay, () {
      final bid = notifier.getAiBid();
      notifier.placeBid(bid);
      onStateChanged?.call();
      _scheduleAiBid();
    });
  }

  void _handleTrumpSelection() {
    final state = notifier.state;
    if (state.phase != GamePhase.trumpSelection) return;
    if (state.declarer?.isHuman == true) return;

    final suit = notifier.getAiTrumpChoice();
    notifier.chooseTrump(suit);
    onStateChanged?.call();
    _triggerAiIfNeeded();
  }

  /// Trigger AI card plays until it's the human's turn.
  void _triggerAiIfNeeded() {
    _aiTimer?.cancel();

    final state = notifier.state;
    if (state.phase == GamePhase.roundEnd ||
        state.phase == GamePhase.matchEnd) {
      return;
    }
    if (state.phase != GamePhase.playing) return;

    // Check if human controls this turn (own seat or dummy)
    if (state.isHumanTurn) return;

    _aiTimer = Timer(aiDelay, () {
      final card = notifier.getAiPlay();
      notifier.playCard(notifier.state.currentPlayer, card);
      onStateChanged?.call();
      _triggerAiIfNeeded();
    });
  }

  void dispose() {
    _aiTimer?.cancel();
  }
}
