import 'package:batak/domain/models/card.dart';
import 'package:batak/domain/models/player.dart';
import 'package:batak/domain/services/rules_engine.dart';
import 'package:batak/game/game_controller.dart';
import 'package:batak/game/game_notifier.dart';
import 'package:batak/game/game_phase.dart';
import 'package:batak/ui/widgets/opponent_hand.dart';
import 'package:batak/ui/widgets/player_hand.dart';
import 'package:batak/ui/widgets/player_label.dart';
import 'package:batak/ui/widgets/score_board.dart';
import 'package:batak/ui/widgets/trick_area.dart';
import 'package:batak/ui/widgets/trump_indicator.dart';
import 'package:flutter/material.dart';

/// Main game screen showing the full table.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameNotifier _notifier;
  late final GameController _controller;

  @override
  void initState() {
    super.initState();
    _notifier = GameNotifier();
    _controller = GameController(
      notifier: _notifier,
      onStateChanged: () => setState(() {}),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.startMatch();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _notifier.state;
    final size = MediaQuery.of(context).size;
    final isDummyNorth = state.dummy == PlayerPosition.north;
    final showDummyNorth =
        isDummyNorth && state.phase != GamePhase.idle && state.phase != GamePhase.bidding;
    final isHumanDeclarer = state.declarer == PlayerPosition.south;

    return Scaffold(
      body: Container(
        color: const Color(0xFF1B5E20),
        child: SafeArea(
          child: Stack(
            children: [
              // Top bar: Score + Trump
              Positioned(
                top: 8,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ScoreBoard(
                      scores: state.totalScores,
                      round: state.roundNumber,
                    ),
                    const SizedBox(width: 12),
                    TrumpIndicator(trumpSuit: state.trumpSuit),
                    if (state.declarer != null) ...[
                      const SizedBox(width: 8),
                      _declarerBadge(state),
                    ],
                  ],
                ),
              ),

              // North - top center
              // If North is dummy: show face-up cards (human declarer controls them)
              // If North is NOT dummy: show face-down cards
              Positioned(
                top: 60,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    PlayerLabel(
                      name: _playerName(PlayerPosition.north) +
                          (state.dummy == PlayerPosition.north
                              ? ' (Seri)'
                              : ''),
                      tricksWon: _teamTricksForPlayer(state, PlayerPosition.north),
                      isActive: state.currentPlayer == PlayerPosition.north,
                      isPartner: true,
                    ),
                    const SizedBox(height: 4),
                    if (showDummyNorth)
                      PlayerHand(
                        cards: _playerHand(state, PlayerPosition.north),
                        legalCards: _legalPlaysForPosition(state, PlayerPosition.north),
                        onCardSelected: isHumanDeclarer
                            ? (card) => _controller.humanPlayCard(card, PlayerPosition.north)
                            : null,
                      )
                    else
                      OpponentHand(
                        cardCount: _handSize(state, PlayerPosition.north),
                        axis: Axis.horizontal,
                      ),
                  ],
                ),
              ),

              // West - left
              Positioned(
                left: 8,
                top: size.height * 0.3,
                child: Column(
                  children: [
                    PlayerLabel(
                      name: _playerName(PlayerPosition.west),
                      tricksWon: _teamTricksForPlayer(state, PlayerPosition.west),
                      isActive: state.currentPlayer == PlayerPosition.west,
                    ),
                    const SizedBox(height: 4),
                    OpponentHand(
                      cardCount: _handSize(state, PlayerPosition.west),
                      axis: Axis.vertical,
                    ),
                  ],
                ),
              ),

              // East - right
              Positioned(
                right: 8,
                top: size.height * 0.3,
                child: Column(
                  children: [
                    PlayerLabel(
                      name: _playerName(PlayerPosition.east),
                      tricksWon: _teamTricksForPlayer(state, PlayerPosition.east),
                      isActive: state.currentPlayer == PlayerPosition.east,
                    ),
                    const SizedBox(height: 4),
                    OpponentHand(
                      cardCount: _handSize(state, PlayerPosition.east),
                      axis: Axis.vertical,
                    ),
                  ],
                ),
              ),

              // Center: Trick area
              Positioned(
                top: size.height * 0.32,
                left: 0,
                right: 0,
                child: Center(child: TrickArea(trick: state.currentTrick)),
              ),

              // Bottom: Human player's hand (South)
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PlayerLabel(
                      name: _playerName(PlayerPosition.south) +
                          (state.declarer == PlayerPosition.south
                              ? ' (Ihaleci)'
                              : ''),
                      tricksWon: _teamTricksForPlayer(state, PlayerPosition.south),
                      isActive: state.currentPlayer == PlayerPosition.south,
                    ),
                    const SizedBox(height: 4),
                    PlayerHand(
                      cards: _playerHand(state, PlayerPosition.south),
                      legalCards: _legalPlaysForPosition(state, PlayerPosition.south),
                      onCardSelected: (card) =>
                          _controller.humanPlayCard(card, PlayerPosition.south),
                    ),
                  ],
                ),
              ),

              // Turn indicator for human declarer controlling dummy
              if (isHumanDeclarer &&
                  state.phase == GamePhase.playing &&
                  state.currentPlayer == PlayerPosition.north)
                Positioned(
                  top: 48,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD700),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Ortaginin elini oynuyorsun',
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: 13,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),

              // Bidding overlay
              if (state.phase == GamePhase.bidding &&
                  state.currentPlayer == PlayerPosition.south)
                _buildBiddingOverlay(context),

              // Trump selection overlay
              if (state.phase == GamePhase.trumpSelection &&
                  state.declarer?.isHuman == true)
                _buildTrumpSelectionOverlay(context),

              // Round end overlay
              if (state.phase == GamePhase.roundEnd ||
                  state.phase == GamePhase.matchEnd)
                _buildRoundEndOverlay(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _declarerBadge(dynamic state) {
    final s = _notifier.state;
    final name = s.declarer?.isHuman == true ? 'Sen' : _playerName(s.declarer!);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text('Ihaleci: $name',
          style: const TextStyle(color: Colors.white70, fontSize: 11)),
    );
  }

  Widget _buildBiddingOverlay(BuildContext context) {
    final highest = _notifier.state.highestBidValue;
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.symmetric(horizontal: 40),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Ihale',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('En yuksek: $highest',
                style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (int i = _max(highest + 1, 5); i <= 13; i++)
                  ElevatedButton(
                    onPressed: () => _controller.humanBid(i),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(44, 36),
                    ),
                    child: Text('$i'),
                  ),
                ElevatedButton(
                  onPressed: () => _controller.humanBid(0),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(60, 36),
                  ),
                  child: const Text('Pas'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrumpSelectionOverlay(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.symmetric(horizontal: 40),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Koz Sec',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Ortagin elini ac ve kozu sec',
                style: TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: Suit.values.map((suit) {
                final isRed = suit == Suit.hearts || suit == Suit.diamonds;
                final symbol = BatakCard(suit, Rank.ace).suitSymbol;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: GestureDetector(
                    onTap: () => _controller.humanChooseTrump(suit),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(symbol,
                          style: TextStyle(
                              fontSize: 36,
                              color: isRed ? Colors.red : Colors.black)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoundEndOverlay(BuildContext context) {
    final isMatchEnd = _notifier.state.phase == GamePhase.matchEnd;
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        margin: const EdgeInsets.symmetric(horizontal: 40),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isMatchEnd ? 'Mac Bitti!' : 'Raunt Bitti',
              style: const TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 22,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _scoreRow('Biz', _notifier.state.totalScores[Team.northSouth] ?? 0),
            _scoreRow('Onlar', _notifier.state.totalScores[Team.eastWest] ?? 0),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (isMatchEnd) {
                  _controller.startMatch();
                } else {
                  _controller.nextRound();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
              ),
              child: Text(isMatchEnd ? 'Yeni Mac' : 'Sonraki Raunt'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scoreRow(String label, int score) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 16)),
          Text('$score',
              style: const TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // Helpers
  List<BatakCard> _playerHand(dynamic state, PlayerPosition pos) {
    try {
      return _notifier.state.playerAt(pos).hand;
    } catch (_) {
      return [];
    }
  }

  int _handSize(dynamic state, PlayerPosition pos) {
    try {
      return _notifier.state.playerAt(pos).hand.length;
    } catch (_) {
      return 0;
    }
  }

  int _teamTricksForPlayer(dynamic state, PlayerPosition pos) {
    return _notifier.state.tricksWon[pos.team] ?? 0;
  }

  /// Get legal plays for a specific position.
  /// Only returns cards if it's that position's turn AND the human controls it.
  List<BatakCard> _legalPlaysForPosition(dynamic state, PlayerPosition pos) {
    final s = _notifier.state;
    if (s.phase != GamePhase.playing || s.currentTrick == null) return [];
    if (s.currentPlayer != pos) return [];

    // Human controls South always. Human controls dummy if human is declarer.
    final isHumanControlled = pos == PlayerPosition.south ||
        (pos == s.dummy && s.declarer == PlayerPosition.south);
    if (!isHumanControlled) return [];

    try {
      final hand = s.playerAt(pos).hand;
      return RulesEngine.legalPlays(hand, s.currentTrick!);
    } catch (_) {
      return [];
    }
  }

  String _playerName(PlayerPosition pos) =>
      _notifier.state.playerAt(pos).name;
}

int _max(int a, int b) => a > b ? a : b;
