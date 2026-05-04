import 'package:batak/domain/models/card.dart';
import 'package:batak/ui/theme/card_theme.dart';
import 'package:flutter/material.dart';

/// Paints the face of a playing card.
class CardFacePainter extends CustomPainter {
  final BatakCard card;
  final bool highlighted;

  CardFacePainter(this.card, {this.highlighted = false});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(BatakCardTheme.borderRadius),
    );

    // Card background
    final bgPaint = Paint()..color = BatakCardTheme.cardFaceColor;
    canvas.drawRRect(rrect, bgPaint);

    // Border
    final borderPaint = Paint()
      ..color = BatakCardTheme.cardBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(rrect, borderPaint);

    // Highlight glow
    if (highlighted) {
      final glowPaint = Paint()
        ..color = const Color(0xFFFFD700).withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawRRect(rrect, glowPaint);
    }

    final isRed =
        card.suit == Suit.hearts || card.suit == Suit.diamonds;
    final color = isRed ? Colors.red : Colors.black;

    // Rank text (top-left)
    final rankPainter = TextPainter(
      text: TextSpan(
        text: card.rank.display,
        style: TextStyle(
          color: color,
          fontSize: size.width * 0.22,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    rankPainter.paint(canvas, Offset(size.width * 0.08, size.height * 0.03));

    // Suit symbol (below rank)
    final suitPainter = TextPainter(
      text: TextSpan(
        text: card.suitSymbol,
        style: TextStyle(
          color: color,
          fontSize: size.width * 0.25,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    suitPainter.paint(
        canvas, Offset(size.width * 0.08, size.height * 0.15));

    // Center suit (large)
    final centerSuitPainter = TextPainter(
      text: TextSpan(
        text: card.suitSymbol,
        style: TextStyle(
          color: color,
          fontSize: size.width * 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    centerSuitPainter.paint(
      canvas,
      Offset(
        (size.width - centerSuitPainter.width) / 2,
        (size.height - centerSuitPainter.height) / 2,
      ),
    );

    // Bottom-right rank + suit (inverted)
    final bottomRankPainter = TextPainter(
      text: TextSpan(
        text: card.rank.display,
        style: TextStyle(
          color: color,
          fontSize: size.width * 0.18,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    bottomRankPainter.paint(
      canvas,
      Offset(
        size.width - bottomRankPainter.width - size.width * 0.08,
        size.height - bottomRankPainter.height - size.height * 0.03,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CardFacePainter oldDelegate) =>
      card != oldDelegate.card || highlighted != oldDelegate.highlighted;
}

/// Paints the back of a playing card.
class CardBackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(BatakCardTheme.borderRadius),
    );

    // Background
    canvas.drawRRect(
      rrect,
      Paint()..color = BatakCardTheme.cardBackColor,
    );

    // Diamond lattice pattern
    final patternPaint = Paint()
      ..color = BatakCardTheme.cardBackPattern
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const step = 8.0;
    for (double i = -size.height; i < size.width + size.height; i += step) {
      canvas.drawLine(Offset(i, 0), Offset(i - size.height, size.height),
          patternPaint);
      canvas.drawLine(Offset(i, 0), Offset(i + size.height, size.height),
          patternPaint);
    }

    // Inner border
    final innerRect = Rect.fromLTWH(4, 4, size.width - 8, size.height - 8);
    final innerRrect = RRect.fromRectAndRadius(
      innerRect,
      const Radius.circular(BatakCardTheme.borderRadius - 2),
    );
    canvas.drawRRect(
      innerRrect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Border
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = BatakCardTheme.cardBorderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant CardBackPainter oldDelegate) => false;
}
