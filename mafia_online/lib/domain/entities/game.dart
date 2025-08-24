import 'package:equatable/equatable.dart';
import 'player.dart';

enum GamePhase {
  lobby,
  night,
  day,
  voting,
  gameOver,
}

enum GameResult {
  mafiaWins,
  civiliansWin,
  ongoing,
}

class GameAction extends Equatable {
  final String playerId;
  final String? targetId;
  final String actionType; // 'kill', 'heal', 'investigate', 'vote', 'speak'
  final String? message;
  final DateTime timestamp;

  const GameAction({
    required this.playerId,
    this.targetId,
    required this.actionType,
    this.message,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [playerId, targetId, actionType, message, timestamp];
}

class Game extends Equatable {
  final String id;
  final List<Player> players;
  final GamePhase currentPhase;
  final int dayNumber;
  final int timeRemaining; // seconds
  final List<GameAction> gameLog;
  final Map<String, String> nightActions; // playerId -> targetId
  final Map<String, String> votes; // voterId -> targetId
  final List<String> chatMessages;
  final GameResult result;
  final String? killedPlayerId; // Tunda o'ldirilgan o'yinchi
  final String? investigationResult; // Sheriff tekshiruvi natijasi

  const Game({
    required this.id,
    required this.players,
    this.currentPhase = GamePhase.lobby,
    this.dayNumber = 1,
    this.timeRemaining = 0,
    this.gameLog = const [],
    this.nightActions = const {},
    this.votes = const {},
    this.chatMessages = const [],
    this.result = GameResult.ongoing,
    this.killedPlayerId,
    this.investigationResult,
  });

  Game copyWith({
    String? id,
    List<Player>? players,
    GamePhase? currentPhase,
    int? dayNumber,
    int? timeRemaining,
    List<GameAction>? gameLog,
    Map<String, String>? nightActions,
    Map<String, String>? votes,
    List<String>? chatMessages,
    GameResult? result,
    String? killedPlayerId,
    String? investigationResult,
  }) {
    return Game(
      id: id ?? this.id,
      players: players ?? this.players,
      currentPhase: currentPhase ?? this.currentPhase,
      dayNumber: dayNumber ?? this.dayNumber,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      gameLog: gameLog ?? this.gameLog,
      nightActions: nightActions ?? this.nightActions,
      votes: votes ?? this.votes,
      chatMessages: chatMessages ?? this.chatMessages,
      result: result ?? this.result,
      killedPlayerId: killedPlayerId ?? this.killedPlayerId,
      investigationResult: investigationResult ?? this.investigationResult,
    );
  }

  List<Player> get alivePlayers => players.where((p) => p.isAlive).toList();
  List<Player> get deadPlayers => players.where((p) => !p.isAlive).toList();
  List<Player> get mafiaPlayers => players.where((p) => p.isMafia).toList();
  List<Player> get aliveMafia => alivePlayers.where((p) => p.isMafia).toList();
  List<Player> get aliveCivilians => alivePlayers.where((p) => !p.isMafia).toList();
  
  Player? get humanPlayer => players.where((p) => p.isHuman).firstOrNull;
  Player? get sheriff => players.where((p) => p.isSheriff).firstOrNull;
  Player? get doctor => players.where((p) => p.isDoctor).firstOrNull;

  bool get isGameOver => result != GameResult.ongoing;

  String get phaseDisplayName {
    switch (currentPhase) {
      case GamePhase.lobby:
        return 'Kutish xonasi';
      case GamePhase.night:
        return 'Kecha - ${dayNumber}-kun';
      case GamePhase.day:
        return 'Kun - ${dayNumber}-kun';
      case GamePhase.voting:
        return 'Ovoz berish - ${dayNumber}-kun';
      case GamePhase.gameOver:
        return 'O\'yin tugadi';
    }
  }

  @override
  List<Object?> get props => [
        id,
        players,
        currentPhase,
        dayNumber,
        timeRemaining,
        gameLog,
        nightActions,
        votes,
        chatMessages,
        result,
        killedPlayerId,
        investigationResult,
      ];
}

extension ListExtension<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
