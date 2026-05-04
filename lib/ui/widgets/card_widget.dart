import 'package:batak/domain/models/card.dart';
import 'package:batak/ui/theme/card_theme.dart';
import 'package:batak/ui/widgets/card_painter.dart';
import 'package:flutter/material.dart';

class CardWidget extends StatelessWidget {
  final BatakCard? card;
  final bool faceUp;
  final bool highlighted;
  final bool small;
  final VoidCallback? onTap;

  const CardWidget({
    super.key,
    this.card,
    this.faceUp = true,
    this.highlighted = false,
    this.small = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = small
        ? BatakCardTheme.smallCardSize
        : BatakCardTheme.cardSize;

    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        size: size,
        painter: card != null && faceUp
            ? CardFacePainter(card!, highlighted: highlighted)
            : CardBackPainter(),
      ),
    );
  }
}
