import 'package:batak/domain/models/card.dart';
import 'package:batak/domain/models/player.dart';
import 'package:batak/domain/services/rules_engine.dart';
import 'package:batak/game/game_phase.dart';
import 'package:batak/game/game_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GameNotifier', () {
    late GameNotifier notifier;

    setUp(() {
      notifier = GameNotifier();
    });

    test('initial state is idle', () {
      expect(notifier.state.phase, GamePhase.idle);
    });

    test('startNewMatch sets phase to bidding', () {
      notifier.startNewMatch();
      expect(notifier.state.phase, GamePhase.bidding);
    });

    test('startNewMatch deals 13 cards to each player', () {
      notifier.startNewMatch();
      for (final player in notifier.state.players) {
        expect(player.hand.length, 13);
      }
    });

    test('bidding starts with dealer.next (West in round 1)', () {
      notifier.startNewMatch();
      expect(notifier.state.dealer, PlayerPosition.south);
      expect(notifier.state.currentPlayer, PlayerPosition.west);
    });

    test('bidding phase tracks bids', () {
      notifier.startNewMatch();
      // West bids first
      notifier.placeBid(5);
      expect(notifier.state.bids.length, 1);
    });

    test('invalid bid is rejected', () {
      notifier.startNewMatch();
      final result = notifier.placeBid(3);
      expect(result, isNotNull);
    });

    test('declarer and dummy are set after bidding', () {
      notifier.startNewMatch();
      // Order: West, North, East, South
      notifier.placeBid(5); // West bids 5
      notifier.placeBid(0); // North passes
      notifier.placeBid(0); // East passes
      notifier.placeBid(0); // South passes

      expect(notifier.state.phase, GamePhase.trumpSelection);
      expect(notifier.state.declarer, PlayerPosition.west);
      expect(notifier.state.dummy, PlayerPosition.east);
      expect(notifier.state.winningBid!.bidder, PlayerPosition.west);
    });

    test('South can win bid and North becomes dummy', () {
      notifier.startNewMatch();
      // Order: West, North, East, South
      notifier.placeBid(0);     // West passes
      notifier.placeBid(0);     // North passes
      notifier.placeBid(0);     // East passes
      notifier.placeBid(7);     // South bids 7

      expect(notifier.state.phase, GamePhase.trumpSelection);
      expect(notifier.state.declarer, PlayerPosition.south);
      expect(notifier.state.dummy, PlayerPosition.north);
    });

    test('dummy is always partner of declarer', () {
      notifier.startNewMatch();
      notifier.placeBid(5);
      notifier.placeBid(0);
      notifier.placeBid(0);
      notifier.placeBid(0);
      expect(notifier.state.dummy, notifier.state.declarer!.partner);
    });

    test('isHumanTurn when human is declarer', () {
      notifier.startNewMatch();
      // South wins bid
      notifier.placeBid(0);
      notifier.placeBid(0);
      notifier.placeBid(0);
      notifier.placeBid(7);
      notifier.chooseTrump(Suit.spades);

      expect(notifier.state.declarer, PlayerPosition.south);
      expect(notifier.state.isHumanTurn, isTrue);
    });

    test('can play a card after bidding and trump selection', () {
      notifier.startNewMatch();
      notifier.placeBid(5);
      notifier.placeBid(0);
      notifier.placeBid(0);
      notifier.placeBid(0);
      notifier.chooseTrump(Suit.spades);
      expect(notifier.state.phase, GamePhase.playing);

      final current = notifier.state.currentPlayer;
      final hand = notifier.state.playerAt(current).hand;
      final legal = RulesEngine.legalPlays(hand, notifier.state.currentTrick!);
      if (legal.isNotEmpty) {
        final result = notifier.playCard(current, legal.first);
        expect(result, isNull);
      }
    });

    test('playing complete round reaches roundEnd', () {
      notifier.startNewMatch();
      // South wins bid
      notifier.placeBid(0);
      notifier.placeBid(0);
      notifier.placeBid(0);
      notifier.placeBid(5);
      notifier.chooseTrump(Suit.spades);

      // Play all 13 tricks
      for (int trick = 0; trick < 13; trick++) {
        for (int turn = 0; turn < 4; turn++) {
          if (notifier.state.phase != GamePhase.playing) break;
          final current = notifier.state.currentPlayer;
          final hand = notifier.state.playerAt(current).hand;
          if (hand.isEmpty) break;
          final legal = RulesEngine.legalPlays(hand, notifier.state.currentTrick!);
          if (legal.isEmpty) break;

          final isHumanControlled = current == PlayerPosition.south ||
              (current == notifier.state.dummy &&
                  notifier.state.declarer == PlayerPosition.south);

          if (isHumanControlled) {
            notifier.playCard(current, legal.first);
          } else {
            final card = notifier.getAiPlay();
            notifier.playCard(current, card);
          }
        }
      }

      expect(
        notifier.state.phase,
        anyOf(GamePhase.roundEnd, GamePhase.matchEnd),
      );
    });

    test('all passed re-deals', () {
      notifier.startNewMatch();
      final round1 = notifier.state.roundNumber;
      notifier.placeBid(0);
      notifier.placeBid(0);
      notifier.placeBid(0);
      notifier.placeBid(0);
      expect(notifier.state.phase, GamePhase.bidding);
      expect(notifier.state.roundNumber, round1 + 1);
    });
  });
}
