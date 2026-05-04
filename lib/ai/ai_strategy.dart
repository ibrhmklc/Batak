import 'package:batak/domain/models/card.dart';
import 'package:batak/game/game_state.dart';

/// Interface for AI decision-making.
abstract class AiStrategy {
  /// Decide a bid value. 0 = pass, 5-13 = real bid.
  int decideBid(GameState state, List<BatakCard> hand);

  /// Choose which card to play from legal options.
  BatakCard decidePlay(GameState state, List<BatakCard> legalCards);
}
