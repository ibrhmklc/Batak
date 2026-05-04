import 'dart:math';

import 'package:batak/ai/bidding_ai.dart';
import 'package:batak/ai/playing_ai.dart';
import 'package:batak/domain/models/bid.dart';
import 'package:batak/domain/models/card.dart';
import 'package:batak/domain/models/deck.dart';
import 'package:batak/domain/models/game_config.dart';
import 'package:batak/domain/models/player.dart';
import 'package:batak/domain/models/trick.dart';
import 'package:batak/domain/services/rules_engine.dart';
import 'package:batak/domain/services/scoring_service.dart';
import 'package:batak/game/game_phase.dart';
import 'package:batak/game/game_state.dart';

/// Central game state manager.
/// Handles all state transitions: dealing, bidding, playing, scoring.
class GameNotifier {
  GameState _state = const GameState();
  final BiddingAi _biddingAi = BiddingAi();
  final PlayingAi _playingAi = PlayingAi();

  GameState get state => _state;

  /// Start a new match (resets everything).
  void startNewMatch() {
    _state = const GameState();
    startNewRound();
  }

  /// Start a new round: shuffle, deal, begin bidding.
  void startNewRound() {
    final deck = Deck()..shuffle(Random());
    final hands = deck.deal(GameConfig.playerCount);
    final newRound = _state.roundNumber + 1;
    final newDealer = _state.roundNumber == 0
        ? PlayerPosition.south
        : _state.dealer.next;

    final players = PlayerPosition.values.map((pos) {
      return Player(
        position: pos,
        name: _playerName(pos),
        hand: hands[pos.index],
      );
    }).toList();

    _state = _state.copyWith(
      phase: GamePhase.bidding,
      players: players,
      dealer: newDealer,
      currentPlayer: newDealer.next,
      bids: [],
      clearWinningBid: true,
      clearTrumpSuit: true,
      clearCurrentTrick: true,
      completedTricks: [],
      tricksWon: {Team.northSouth: 0, Team.eastWest: 0},
      roundNumber: newRound,
      clearDeclarer: true,
      clearDummy: true,
    );
  }

  /// Place a bid for the current player.
  String? placeBid(int tricks) {
    final error = RulesEngine.validateBid(tricks, _state.highestBidValue);
    if (error != null) return error;

    final bid = Bid(bidder: _state.currentPlayer, tricks: tricks);
    final newBids = [..._state.bids, bid];

    if (newBids.length >= 4) {
      return _finalizeBidding(newBids);
    }

    _state = _state.copyWith(
      bids: newBids,
      currentPlayer: _state.currentPlayer.next,
    );
    return null;
  }

  int getAiBid() {
    final player = _state.playerAt(_state.currentPlayer);
    return _biddingAi.decideBid(_state, player.hand);
  }

  String? _finalizeBidding(List<Bid> bids) {
    final realBids = bids.where((b) => !b.isPass).toList();

    if (realBids.isEmpty) {
      _state = _state.copyWith(bids: bids);
      startNewRound();
      return null;
    }

    realBids.sort((a, b) => b.tricks.compareTo(a.tricks));
    final winningBid = realBids.first;
    final declarerPos = winningBid.bidder;
    final dummyPos = declarerPos.partner;

    _state = _state.copyWith(
      bids: bids,
      winningBid: winningBid,
      currentPlayer: declarerPos,
      phase: GamePhase.trumpSelection,
      declarer: declarerPos,
      dummy: dummyPos,
    );
    return null;
  }

  /// Choose trump suit. Dummy's hand is now exposed.
  void chooseTrump(Suit suit) {
    _state = _state.copyWith(
      trumpSuit: suit,
      phase: GamePhase.playing,
      currentTrick: Trick(
        leader: _state.declarer!,
        trumpSuit: suit,
      ),
      currentPlayer: _state.declarer!,
    );
  }

  Suit getAiTrumpChoice() {
    final player = _state.playerAt(_state.declarer!);
    return _biddingAi.chooseTrump(player.hand);
  }

  /// Play a card for the given [position] (the actual seat at the table).
  /// The declarer controls both their own and dummy's cards.
  String? playCard(PlayerPosition position, BatakCard card) {
    if (_state.phase != GamePhase.playing) return 'Oyun asamasinda degil';
    if (_state.currentPlayer != position) return 'Senin siran degil';

    final player = _state.playerAt(position);
    if (!player.hand.contains(card)) return 'Bu kart elinde yok';

    final legal = RulesEngine.legalPlays(player.hand, _state.currentTrick!);
    if (!legal.contains(card)) return 'Bu karti oynayamazsin';

    // Remove card from hand
    final newHand = List<BatakCard>.from(player.hand)..remove(card);
    final newPlayers = _state.players.map((p) {
      if (p.position == position) return p.copyWith(hand: newHand);
      return p;
    }).toList();

    // Add card to trick
    final newTrick = _state.currentTrick!.copy()..playCard(position, card);

    if (newTrick.isComplete) {
      return _completeTrick(newTrick, newPlayers);
    }

    _state = _state.copyWith(
      players: newPlayers,
      currentTrick: newTrick,
      currentPlayer: position.next,
    );
    return null;
  }

  /// Get AI's card choice for current player.
  /// If it's the dummy's turn, the AI declarer decides what to play from dummy's hand.
  BatakCard getAiPlay() {
    final pos = _state.currentPlayer;
    final player = _state.playerAt(pos);
    final legal = RulesEngine.legalPlays(player.hand, _state.currentTrick!);
    return _playingAi.decidePlay(_state, legal);
  }

  /// Get legal plays for a specific position (used by human declarer for dummy).
  List<BatakCard> getLegalPlays(PlayerPosition position) {
    final player = _state.playerAt(position);
    if (_state.currentTrick == null) return [];
    return RulesEngine.legalPlays(player.hand, _state.currentTrick!);
  }

  String? _completeTrick(Trick trick, List<Player> players) {
    final winner = trick.determineWinner();
    final winnerTeam = winner.team;
    final newTricksWon = Map<Team, int>.from(_state.tricksWon);
    newTricksWon[winnerTeam] = (newTricksWon[winnerTeam] ?? 0) + 1;

    final newCompletedTricks = [..._state.completedTricks, trick];

    if (newCompletedTricks.length >= GameConfig.cardsPerPlayer) {
      return _endRound(players, newTricksWon, newCompletedTricks);
    }

    _state = _state.copyWith(
      phase: GamePhase.trickEnd,
      players: players,
      clearCurrentTrick: true,
      completedTricks: newCompletedTricks,
      tricksWon: newTricksWon,
    );

    // Next trick, winner leads
    _state = _state.copyWith(
      phase: GamePhase.playing,
      currentPlayer: winner,
      currentTrick: Trick(leader: winner, trumpSuit: _state.trumpSuit),
    );
    return null;
  }

  String? _endRound(
    List<Player> players,
    Map<Team, int> tricksWon,
    List<Trick> completedTricks,
  ) {
    final roundScores = ScoringService.calculateRoundScore(
      winningBid: _state.winningBid!,
      tricksWon: tricksWon,
    );

    final newTotalScores = Map<Team, int>.from(_state.totalScores);
    for (final entry in roundScores.entries) {
      newTotalScores[entry.key] = (newTotalScores[entry.key] ?? 0) + entry.value;
    }

    final winner = ScoringService.matchWinner(
      newTotalScores,
      GameConfig.matchTargetScore,
    );

    _state = _state.copyWith(
      phase: winner != null ? GamePhase.matchEnd : GamePhase.roundEnd,
      players: players,
      clearCurrentTrick: true,
      completedTricks: completedTricks,
      tricksWon: tricksWon,
      totalScores: newTotalScores,
    );
    return null;
  }

  String _playerName(PlayerPosition pos) => switch (pos) {
        PlayerPosition.south => 'Sen',
        PlayerPosition.north => 'Ortak',
        PlayerPosition.east => 'Dogu',
        PlayerPosition.west => 'Bati',
      };
}
