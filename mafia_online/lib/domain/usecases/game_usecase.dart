import '../entities/game.dart';
import '../entities/player.dart';
import '../repositories/game_repository.dart';

class GameUsecase {
  final GameRepository repository;

  GameUsecase({required this.repository});

  Future<Game> createNewGame(int totalPlayers) async {
    print('🎮 [GameUsecase] Creating new game with $totalPlayers players');
    return await repository.createGame(totalPlayers);
  }

  Future<Game> startGame(Game game) async {
    print('🚀 [GameUsecase] Starting game ${game.id}');
    return await repository.startGame(game);
  }

  Future<Game> performPlayerAction(
    Game game,
    String playerId,
    String actionType,
    String? targetId,
  ) async {
    print('⚡ [GameUsecase] Player $playerId performing $actionType on $targetId');
    
    switch (actionType) {
      case 'kill':
      case 'heal':
      case 'investigate':
        return await repository.performNightAction(game, playerId, actionType, targetId);
      default:
        throw Exception('Unknown action type: $actionType');
    }
  }

  Future<Game> castVote(Game game, String voterId, String targetId) async {
    print('🗳️ [GameUsecase] Player $voterId voting for $targetId');
    return await repository.castVote(game, voterId, targetId);
  }

  Future<Game> sendChatMessage(Game game, String playerId, String message) async {
    print('💬 [GameUsecase] Player $playerId: $message');
    return await repository.sendChatMessage(game, playerId, message);
  }

  Future<Game> nextPhase(Game game) async {
    print('⏭️ [GameUsecase] Moving to next phase from ${game.currentPhase}');
    
    Game updatedGame = game;
    
    // Process current phase actions
    switch (game.currentPhase) {
      case GamePhase.night:
        updatedGame = await repository.processNightActions(game);
        break;
      case GamePhase.voting:
        updatedGame = await repository.processVoting(game);
        break;
      default:
        break;
    }
    
    // Move to next phase
    updatedGame = await repository.nextPhase(updatedGame);
    
    // Check game result
    final result = await repository.checkGameResult(updatedGame);
    if (result != GameResult.ongoing) {
      updatedGame = updatedGame.copyWith(
        result: result,
        currentPhase: GamePhase.gameOver,
      );
    }
    
    return updatedGame;
  }

  Future<Game> processBotActions(Game game) async {
    print('🤖 [GameUsecase] Processing bot actions for phase ${game.currentPhase}');
    
    final botActions = await repository.getBotActions(game, game.currentPhase);
    Game updatedGame = game;
    
    for (final action in botActions) {
      switch (action.actionType) {
        case 'kill':
        case 'heal':
        case 'investigate':
          updatedGame = await repository.performNightAction(
            updatedGame,
            action.playerId,
            action.actionType,
            action.targetId,
          );
          break;
        case 'vote':
          if (action.targetId != null) {
            updatedGame = await repository.castVote(
              updatedGame,
              action.playerId,
              action.targetId!,
            );
          }
          break;
        case 'speak':
          if (action.message != null) {
            updatedGame = await repository.sendChatMessage(
              updatedGame,
              action.playerId,
              action.message!,
            );
          }
          break;
      }
      
      // Small delay between bot actions
      await Future.delayed(Duration(milliseconds: 500));
    }
    
    return updatedGame;
  }

  Future<String> getBotChatMessage(Game game, Player bot) async {
    return await repository.getBotChatMessage(game, bot);
  }
}
