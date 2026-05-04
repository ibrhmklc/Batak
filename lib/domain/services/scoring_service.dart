import '../models/bid.dart';
import '../models/player.dart';

/// Score calculation for rounds and matches.
class ScoringService {
  /// Calculate scores for a completed round.
  /// Returns a map of Team -> points earned this round.
  static Map<Team, int> calculateRoundScore({
    required Bid winningBid,
    required Map<Team, int> tricksWon,
  }) {
    final biddingTeam = winningBid.bidder.team;
    final defendingTeam =
        biddingTeam == Team.northSouth ? Team.eastWest : Team.northSouth;
    final bidTarget = winningBid.tricks;
    final biddingTeamTricks = tricksWon[biddingTeam] ?? 0;
    final defendingTeamTricks = tricksWon[defendingTeam] ?? 0;

    final result = <Team, int>{};

    if (biddingTeamTricks >= bidTarget) {
      // Made the contract
      result[biddingTeam] = bidTarget;
    } else {
      // Failed - penalty
      result[biddingTeam] = -bidTarget;
    }

    // Defending team gets their trick count as points
    result[defendingTeam] = defendingTeamTricks;

    return result;
  }

  /// Check if the match has a winner based on total scores.
  static Team? matchWinner(Map<Team, int> totalScores, int targetScore) {
    for (final entry in totalScores.entries) {
      if (entry.value >= targetScore) return entry.key;
    }
    return null;
  }
}
