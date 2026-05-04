import 'package:batak/domain/models/card.dart';
import 'package:batak/ui/theme/card_theme.dart';
import 'package:batak/ui/widgets/card_widget.dart';
import 'package:flutter/material.dart';

/// Displays the human player's hand as a horizontal fan of face-up cards.
class PlayerHand extends StatelessWidget {
  final List<BatakCard> cards;
  final List<BatakCard> legalCards;
  final ValueChanged<BatakCard>? onCardSelected;

  const PlayerHand({
    super.key,
    required this.cards,
    required this.legalCards,
    required this.onCardSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();

    final cardWidth = BatakCardTheme.cardWidth;
    final overlap = cards.length > 7
        ? (MediaQuery.of(context).size.width - cardWidth) / (cards.length - 1)
        : cardWidth * 0.65;

    final totalWidth =
        overlap * (cards.length - 1) + cardWidth;

    return SizedBox(
      height: BatakCardTheme.cardHeight + 20,
      child: OverflowBox(
        maxWidth: totalWidth,
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (int i = 0; i < cards.length; i++)
              Positioned(
                left: i * overlap,
                child: Transform.translate(
                  offset: Offset(0, _verticalArc(i, cards.length)),
                  child: CardWidget(
                    card: cards[i],
                    faceUp: true,
                    highlighted: legalCards.contains(cards[i]),
                    onTap: onCardSelected != null ? () => onCardSelected!(cards[i]) : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  double _verticalArc(int index, int total) {
    final center = (total - 1) / 2;
    final offset = (index - center).abs();
    return offset * 3.0;
  }
}
