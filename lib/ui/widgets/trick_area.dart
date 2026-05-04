import 'package:batak/domain/models/card.dart';
import 'package:batak/domain/models/player.dart';
import 'package:batak/domain/models/trick.dart';
import 'package:batak/ui/theme/card_theme.dart';
import 'package:batak/ui/widgets/card_widget.dart';
import 'package:flutter/material.dart';

/// Central play area showing the 4 cards played in the current trick.
class TrickArea extends StatelessWidget {
  final Trick? trick;

  const TrickArea({super.key, this.trick});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // North (top center)
          if (trick?.cards[PlayerPosition.north] != null)
            Positioned(
              top: 0,
              left: (200 - BatakCardTheme.smallCardWidth) / 2,
              child: CardWidget(
                card: trick!.cards[PlayerPosition.north],
                faceUp: true,
                small: true,
              ),
            ),
          // South (bottom center)
          if (trick?.cards[PlayerPosition.south] != null)
            Positioned(
              bottom: 0,
              left: (200 - BatakCardTheme.smallCardWidth) / 2,
              child: CardWidget(
                card: trick!.cards[PlayerPosition.south],
                faceUp: true,
                small: true,
              ),
            ),
          // West (left center)
          if (trick?.cards[PlayerPosition.west] != null)
            Positioned(
              left: 0,
              top: (180 - BatakCardTheme.smallCardHeight) / 2,
              child: CardWidget(
                card: trick!.cards[PlayerPosition.west],
                faceUp: true,
                small: true,
              ),
            ),
          // East (right center)
          if (trick?.cards[PlayerPosition.east] != null)
            Positioned(
              right: 0,
              top: (180 - BatakCardTheme.smallCardHeight) / 2,
              child: CardWidget(
                card: trick!.cards[PlayerPosition.east],
                faceUp: true,
                small: true,
              ),
            ),
        ],
      ),
    );
  }
}
