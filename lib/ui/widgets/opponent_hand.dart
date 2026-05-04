import 'package:batak/ui/theme/card_theme.dart';
import 'package:batak/ui/widgets/card_widget.dart';
import 'package:flutter/material.dart';

/// Displays an opponent's hand as overlapping face-down cards.
class OpponentHand extends StatelessWidget {
  final int cardCount;
  final Axis axis; // horizontal for North, vertical for East/West

  const OpponentHand({
    super.key,
    required this.cardCount,
    this.axis = Axis.horizontal,
  });

  @override
  Widget build(BuildContext context) {
    if (cardCount == 0) return const SizedBox.shrink();

    if (axis == Axis.horizontal) {
      return _buildHorizontal();
    }
    return _buildVertical();
  }

  Widget _buildHorizontal() {
    final overlap = 18.0;
    final totalWidth = overlap * (cardCount - 1) + BatakCardTheme.smallCardWidth;

    return SizedBox(
      height: BatakCardTheme.smallCardHeight,
      width: totalWidth,
      child: Stack(
        children: [
          for (int i = 0; i < cardCount; i++)
            Positioned(
              left: i * overlap,
              child: const CardWidget(faceUp: false, small: true),
            ),
        ],
      ),
    );
  }

  Widget _buildVertical() {
    final overlap = 14.0;
    final totalHeight = overlap * (cardCount - 1) + BatakCardTheme.smallCardHeight;

    return SizedBox(
      width: BatakCardTheme.smallCardWidth,
      height: totalHeight,
      child: Stack(
        children: [
          for (int i = 0; i < cardCount; i++)
            Positioned(
              top: i * overlap,
              child: const CardWidget(faceUp: false, small: true),
            ),
        ],
      ),
    );
  }
}
