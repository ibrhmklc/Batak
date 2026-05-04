import 'package:batak/domain/models/card.dart';
import 'package:flutter/material.dart';

/// Shows the current trump suit indicator.
class TrumpIndicator extends StatelessWidget {
  final Suit? trumpSuit;

  const TrumpIndicator({super.key, this.trumpSuit});

  @override
  Widget build(BuildContext context) {
    if (trumpSuit == null) return const SizedBox.shrink();

    final isRed =
        trumpSuit == Suit.hearts || trumpSuit == Suit.diamonds;
    final symbol = BatakCard(trumpSuit!, Rank.ace).suitSymbol;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFD700), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Koz ',
              style: TextStyle(color: Colors.white70, fontSize: 11)),
          Text(symbol,
              style: TextStyle(
                color: isRed ? Colors.red : Colors.white,
                fontSize: 22,
              )),
        ],
      ),
    );
  }
}
