import 'dart:math';
import '../../domain/entities/game.dart';
import '../../domain/entities/player.dart';
import '../../domain/repositories/game_repository.dart';
import '../datasources/bot_ai_datasource.dart';

class GameRepositoryImpl implements GameRepository {
  final BotAiDataSource botAiDataSource;
  final Random _random = Random();

  GameRepositoryImpl({required this.botAiDataSource});

  @override
  Future<Game> createGame(int totalPlayers) async {
    print('🎮 [Repository] Creating game with $totalPlayers players');

    final players = _generatePlayers(totalPlayers);

    return Game(
      id: 'game_${DateTime.now().millisecondsSinceEpoch}',
      players: players,
      currentPhase: GamePhase.lobby,
    );
  }

  List<Player> _generatePlayers(int totalPlayers) {
    List<Player> players = [];

    // Human player (always first)
    players.add(
      Player(
        id: 'player_0',
        name: 'Siz',
        role: Role.civilian, // Will be assigned later
        type: PlayerType.human,
      ),
    );

    // Bot players
    for (int i = 1; i < totalPlayers; i++) {
      players.add(
        Player(
          id: 'player_$i',
          name: botAiDataSource.getRandomBotName(),
          role: Role.civilian, // Will be assigned later
          type: PlayerType.bot,
        ),
      );
    }

    // Assign roles
    players = _assignRoles(players);

    return players;
  }

  List<Player> _assignRoles(List<Player> players) {
    final totalPlayers = players.length;
    final mafiaCount = (totalPlayers * 0.3).round().clamp(1, totalPlayers - 3);

    print(
      '👥 [Repository] Assigning roles: $mafiaCount mafia, 1 sheriff, 1 doctor, ${totalPlayers - mafiaCount - 2} civilians',
    );

    List<Role> roles = [];

    // Add mafia roles
    for (int i = 0; i < mafiaCount; i++) {
      roles.add(Role.mafia);
    }

    // Add special roles
    roles.add(Role.sheriff);
    roles.add(Role.doctor);

    // Fill remaining with civilians
    while (roles.length < totalPlayers) {
      roles.add(Role.civilian);
    }

    // Shuffle roles
    roles.shuffle(_random);

    // Assign roles to players
    List<Player> updatedPlayers = [];
    for (int i = 0; i < players.length; i++) {
      updatedPlayers.add(players[i].copyWith(role: roles[i]));
    }

    return updatedPlayers;
  }

  @override
  Future<Game> startGame(Game game) async {
    print('🚀 [Repository] Starting game');

    return game.copyWith(
      currentPhase: GamePhase.night,
      dayNumber: 1,
      timeRemaining: 30, // 30 seconds for night phase
    );
  }

  @override
  Future<Game> nextPhase(Game game) async {
    GamePhase nextPhase;
    int timeRemaining;
    int dayNumber = game.dayNumber;

    switch (game.currentPhase) {
      case GamePhase.lobby:
        nextPhase = GamePhase.night;
        timeRemaining = 30;
        break;
      case GamePhase.night:
        nextPhase = GamePhase.day;
        timeRemaining = 60;
        break;
      case GamePhase.day:
        nextPhase = GamePhase.voting;
        timeRemaining = 45;
        break;
      case GamePhase.voting:
        nextPhase = GamePhase.night;
        timeRemaining = 30;
        dayNumber++;
        break;
      case GamePhase.gameOver:
        nextPhase = GamePhase.gameOver;
        timeRemaining = 0;
        break;
    }

    print('⏭️ [Repository] Phase: ${game.currentPhase} -> $nextPhase');

    return game.copyWith(
      currentPhase: nextPhase,
      timeRemaining: timeRemaining,
      dayNumber: dayNumber,
      nightActions: {}, // Clear night actions
      votes: {}, // Clear votes
    );
  }

  @override
  Future<Game> performNightAction(
    Game game,
    String playerId,
    String actionType,
    String? targetId,
  ) async {
    print('🌙 [Repository] Night action: $playerId $actionType $targetId');

    final updatedActions = Map<String, String>.from(game.nightActions);
    if (targetId != null) {
      updatedActions[playerId] = targetId;
    }

    final action = GameAction(
      playerId: playerId,
      targetId: targetId,
      actionType: actionType,
      timestamp: DateTime.now(),
    );

    return game.copyWith(
      nightActions: updatedActions,
      gameLog: [...game.gameLog, action],
    );
  }

  @override
  Future<Game> castVote(Game game, String voterId, String targetId) async {
    print('🗳️ [Repository] Vote: $voterId -> $targetId');

    final updatedVotes = Map<String, String>.from(game.votes);
    updatedVotes[voterId] = targetId;

    final action = GameAction(
      playerId: voterId,
      targetId: targetId,
      actionType: 'vote',
      timestamp: DateTime.now(),
    );

    return game.copyWith(
      votes: updatedVotes,
      gameLog: [...game.gameLog, action],
    );
  }

  @override
  Future<Game> sendChatMessage(
    Game game,
    String playerId,
    String message,
  ) async {
    final player = game.players.where((p) => p.id == playerId).first;
    final chatMessage = '${player.name}: $message';

    final action = GameAction(
      playerId: playerId,
      actionType: 'speak',
      message: message,
      timestamp: DateTime.now(),
    );

    return game.copyWith(
      chatMessages: [...game.chatMessages, chatMessage],
      gameLog: [...game.gameLog, action],
    );
  }

  @override
  Future<List<GameAction>> getBotActions(Game game, GamePhase phase) async {
    switch (phase) {
      case GamePhase.night:
        return botAiDataSource.getBotNightActions(game);
      case GamePhase.day:
        return botAiDataSource.getBotChatActions(game);
      case GamePhase.voting:
        return botAiDataSource.getBotVotingActions(game);
      default:
        return [];
    }
  }

  @override
  Future<String> getBotChatMessage(Game game, Player bot) async {
    // This is handled in getBotActions for day phase
    return '';
  }

  @override
  Future<Game> processNightActions(Game game) async {
    print('🌙 [Repository] Processing night actions');

    List<Player> updatedPlayers = List.from(game.players);
    String? killedPlayerId;
    String? investigationResult;

    // Reset protection status
    updatedPlayers = updatedPlayers
        .map((p) => p.copyWith(isProtected: false))
        .toList();

    // Process doctor actions first (healing)
    for (final entry in game.nightActions.entries) {
      final actor = game.players.where((p) => p.id == entry.key).first;
      final targetId = entry.value;

      if (actor.isDoctor) {
        final targetIndex = updatedPlayers.indexWhere((p) => p.id == targetId);
        if (targetIndex != -1) {
          updatedPlayers[targetIndex] = updatedPlayers[targetIndex].copyWith(
            isProtected: true,
          );
          print(
            '🏥 [Repository] Doctor ${actor.name} protected ${updatedPlayers[targetIndex].name}',
          );
        }
      }
    }

    // Process mafia actions (killing)
    for (final entry in game.nightActions.entries) {
      final actor = game.players.where((p) => p.id == entry.key).first;
      final targetId = entry.value;

      if (actor.isMafia) {
        final targetIndex = updatedPlayers.indexWhere((p) => p.id == targetId);
        if (targetIndex != -1) {
          final target = updatedPlayers[targetIndex];

          if (!target.isProtected) {
            updatedPlayers[targetIndex] = target.copyWith(isAlive: false);
            killedPlayerId = targetId;
            print('💀 [Repository] Mafia ${actor.name} killed ${target.name}');
          } else {
            print(
              '🛡️ [Repository] ${target.name} was protected from mafia attack',
            );
          }
        }
      }
    }

    // Process sheriff actions (investigation)
    for (final entry in game.nightActions.entries) {
      final actor = game.players.where((p) => p.id == entry.key).first;
      final targetId = entry.value;

      if (actor.isSheriff) {
        final targetIndex = updatedPlayers.indexWhere((p) => p.id == targetId);
        if (targetIndex != -1) {
          updatedPlayers[targetIndex] = updatedPlayers[targetIndex].copyWith(
            isInvestigated: true,
          );
          investigationResult = targetId;
          print(
            '🔍 [Repository] Sheriff ${actor.name} investigated ${updatedPlayers[targetIndex].name}',
          );
        }
      }
    }

    return game.copyWith(
      players: updatedPlayers,
      killedPlayerId: killedPlayerId,
      investigationResult: investigationResult,
    );
  }

  @override
  Future<Game> processVoting(Game game) async {
    print('🗳️ [Repository] Processing votes');

    if (game.votes.isEmpty) {
      print('❌ [Repository] No votes cast');
      return game;
    }

    // Count votes
    Map<String, int> voteCount = {};
    for (final targetId in game.votes.values) {
      voteCount[targetId] = (voteCount[targetId] ?? 0) + 1;
    }

    // Find player with most votes
    String? eliminatedPlayerId;
    int maxVotes = 0;

    for (final entry in voteCount.entries) {
      if (entry.value > maxVotes) {
        maxVotes = entry.value;
        eliminatedPlayerId = entry.key;
      }
    }

    List<Player> updatedPlayers = List.from(game.players);

    if (eliminatedPlayerId != null) {
      final eliminatedIndex = updatedPlayers.indexWhere(
        (p) => p.id == eliminatedPlayerId,
      );
      if (eliminatedIndex != -1) {
        updatedPlayers[eliminatedIndex] = updatedPlayers[eliminatedIndex]
            .copyWith(isAlive: false);
        final eliminatedPlayer = updatedPlayers[eliminatedIndex];
        print(
          '⚖️ [Repository] ${eliminatedPlayer.name} (${eliminatedPlayer.roleDisplayName}) was eliminated by voting',
        );
      }
    }

    return game.copyWith(players: updatedPlayers);
  }

  @override
  Future<GameResult> checkGameResult(Game game) async {
    final alivePlayers = game.alivePlayers;
    final aliveMafia = alivePlayers.where((p) => p.isMafia).toList();
    final aliveCivilians = alivePlayers.where((p) => !p.isMafia).toList();

    if (aliveMafia.isEmpty) {
      print('🎉 [Repository] Civilians win! All mafia eliminated');
      return GameResult.civiliansWin;
    }

    if (aliveMafia.length >= aliveCivilians.length) {
      print('😈 [Repository] Mafia wins! Mafia equals or outnumbers civilians');
      return GameResult.mafiaWins;
    }

    return GameResult.ongoing;
  }
}
