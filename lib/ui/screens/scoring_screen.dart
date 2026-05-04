import 'package:batak/domain/models/player.dart';
import 'package:flutter/material.dart';

/// Round-end score summary screen (alternative to inline overlay).
class ScoringScreen extends StatelessWidget {
  final Map<Team, int> roundScores;
  final Map<Team, int> totalScores;
  final VoidCallback onNextRound;
  final bool isMatchEnd;

  const ScoringScreen({
    super.key,
    required this.roundScores,
    required this.totalScores,
    required this.onNextRound,
    this.isMatchEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFF1B5E20),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isMatchEnd ? 'Maç Bitti!' : 'Raunt Sonu',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFD700),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _scoreTable(),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: onNextRound,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 14),
                    ),
                    child: Text(
                      isMatchEnd ? 'Yeni Maç' : 'Sonraki Raunt',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _scoreTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _tableHeader(),
          const Divider(color: Colors.white24),
          _tableRow('Biz', roundScores[Team.northSouth] ?? 0,
              totalScores[Team.northSouth] ?? 0),
          _tableRow('Onlar', roundScores[Team.eastWest] ?? 0,
              totalScores[Team.eastWest] ?? 0),
        ],
      ),
    );
  }

  Widget _tableHeader() {
    return const Row(
      children: [
        Expanded(child: Text('Takım', style: TextStyle(color: Colors.white54))),
        Expanded(
            child: Text('Bu Raunt',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54))),
        Expanded(
            child: Text('Toplam',
                textAlign: TextAlign.end,
                style: TextStyle(color: Colors.white54))),
      ],
    );
  }

  Widget _tableRow(String team, int roundScore, int total) {
    final roundColor =
        roundScore > 0 ? Colors.greenAccent : Colors.redAccent;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
              child: Text(team,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600))),
          Expanded(
            child: Text(
              '${roundScore > 0 ? '+' : ''}$roundScore',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: roundColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16),
            ),
          ),
          Expanded(
            child: Text('$total',
                textAlign: TextAlign.end,
                style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.bold,
                    fontSize: 18)),
          ),
        ],
      ),
    );
  }
}
