import 'package:batak/domain/models/bid.dart';
import 'package:batak/domain/models/player.dart';
import 'package:batak/domain/services/scoring_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScoringService', () {
    test('bidding team makes contract exactly', () {
      final bid = Bid(bidder: PlayerPosition.south, tricks: 7);
      final tricksWon = {Team.northSouth: 7, Team.eastWest: 6};
      final scores = ScoringService.calculateRoundScore(
        winningBid: bid,
        tricksWon: tricksWon,
      );
      expect(scores[Team.northSouth], 7);
      expect(scores[Team.eastWest], 6);
    });

    test('bidding team exceeds contract', () {
      final bid = Bid(bidder: PlayerPosition.south, tricks: 5);
      final tricksWon = {Team.northSouth: 8, Team.eastWest: 5};
      final scores = ScoringService.calculateRoundScore(
        winningBid: bid,
        tricksWon: tricksWon,
      );
      expect(scores[Team.northSouth], 5); // Gets bid value, not trick count
      expect(scores[Team.eastWest], 5);
    });

    test('bidding team fails contract', () {
      final bid = Bid(bidder: PlayerPosition.west, tricks: 8);
      final tricksWon = {Team.northSouth: 7, Team.eastWest: 6};
      final scores = ScoringService.calculateRoundScore(
        winningBid: bid,
        tricksWon: tricksWon,
      );
      expect(scores[Team.eastWest], -8); // Penalty
      expect(scores[Team.northSouth], 7); // Defending team gets their tricks
    });

    test('matchWinner returns null when no team reached target', () {
      final scores = {Team.northSouth: 50, Team.eastWest: 30};
      expect(ScoringService.matchWinner(scores, 100), isNull);
    });

    test('matchWinner returns correct team', () {
      final scores = {Team.northSouth: 105, Team.eastWest: 30};
      expect(ScoringService.matchWinner(scores, 100), Team.northSouth);
    });
  });
}
