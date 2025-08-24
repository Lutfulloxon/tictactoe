import '../entities/game.dart';
import '../entities/player.dart';

abstract class GameRepository {
  // Game management
  Future<Game> createGame(int totalPlayers);
  Future<Game> startGame(Game game);
  Future<Game> nextPhase(Game game);
  
  // Player actions
  Future<Game> performNightAction(Game game, String playerId, String actionType, String? targetId);
  Future<Game> castVote(Game game, String voterId, String targetId);
  Future<Game> sendChatMessage(Game game, String playerId, String message);
  
  // Bot AI
  Future<List<GameAction>> getBotActions(Game game, GamePhase phase);
  Future<String> getBotChatMessage(Game game, Player bot);
  
  // Game logic
  Future<Game> processNightActions(Game game);
  Future<Game> processVoting(Game game);
  Future<GameResult> checkGameResult(Game game);
}
