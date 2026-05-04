import 'package:batak/domain/models/player.dart';
import 'package:flutter/material.dart';

/// Top bar showing team scores.
class ScoreBoard extends StatelessWidget {
  final Map<Team, int> scores;
  final int round;

  const ScoreBoard({
    super.key,
    required this.scores,
    required this.round,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _teamScore('Biz', scores[Team.northSouth] ?? 0, Colors.greenAccent),
          const SizedBox(width: 20),
          Text('Raunt $round',
              style: const TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(width: 20),
          _teamScore('Onlar', scores[Team.eastWest] ?? 0, Colors.redAccent),
        ],
      ),
    );
  }

  Widget _teamScore(String label, int score, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: TextStyle(color: color, fontSize: 11)),
        Text('$score',
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            )),
      ],
    );
  }
}
