import 'package:batak/domain/models/card.dart';
import 'package:batak/domain/models/player.dart';
import 'package:batak/domain/models/trick.dart';
import 'package:batak/ai/ai_strategy.dart';
import 'package:batak/game/game_state.dart';

/// AI card-playing strategy with partner awareness.
class PlayingAi implements AiStrategy {
  @override
  int decideBid(GameState state, List<BatakCard> hand) {
    throw UnimplementedError('Use BiddingAi for bid decisions');
  }

  @override
  BatakCard decidePlay(GameState state, List<BatakCard> legalCards) {
    if (legalCards.length == 1) return legalCards.first;

    final trick = state.currentTrick!;

    if (trick.cards.isEmpty) {
      return _chooseLead(legalCards, state.trumpSuit);
    }

    final partner = state.currentPlayer.partner;
    final isPartnerWinning =
        trick.cards.containsKey(partner) && trick.determineWinner() == partner;

    if (isPartnerWinning && trick.cards.length == 3) {
      // Partner winning, we're last - play lowest
      return _lowest(legalCards, state.trumpSuit);
    }

    // Try to win
    final canWin = legalCards.where((c) {
      final testTrick = trick.copy()..playCard(state.currentPlayer, c);
      return testTrick.determineWinner() == state.currentPlayer;
    }).toList();

    if (canWin.isNotEmpty) {
      // Win with lowest possible winning card
      return _lowest(canWin, state.trumpSuit);
    }

    // Can't win - discard lowest
    return _lowest(legalCards, state.trumpSuit);
  }

  BatakCard _chooseLead(List<BatakCard> hand, Suit? trumpSuit) {
    // Lead with ace of a non-trump suit
    final nonTrumpAces = hand.where(
        (c) => c.rank == Rank.ace && (trumpSuit == null || c.suit != trumpSuit));
    if (nonTrumpAces.isNotEmpty) return nonTrumpAces.first;

    // Lead trump if we have many
    final trumpCards = hand
        .where((c) => c.suit == trumpSuit)
        .toList()
      ..sort((a, b) => b.rank.value.compareTo(a.rank.value));
    if (trumpCards.length >= 3) return trumpCards.first;

    // Lead highest non-trump
    final nonTrump = hand
        .where((c) => c.suit != trumpSuit)
        .toList()
      ..sort((a, b) => b.rank.value.compareTo(a.rank.value));
    if (nonTrump.isNotEmpty) return nonTrump.first;

    return hand.first;
  }

  /// Return the lowest value card, preferring non-trump.
  BatakCard _lowest(List<BatakCard> cards, Suit? trumpSuit) {
    cards.sort((a, b) {
      // Prefer discarding non-trump
      final aTrump = trumpSuit != null && a.suit == trumpSuit ? 1 : 0;
      final bTrump = trumpSuit != null && b.suit == trumpSuit ? 1 : 0;
      if (aTrump != bTrump) return aTrump - bTrump;
      return a.rank.value.compareTo(b.rank.value);
    });
    return cards.first;
  }
}
