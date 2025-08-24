import 'package:equatable/equatable.dart';
import '../../domain/entities/game.dart';

abstract class GameState extends Equatable {
  const GameState();

  @override
  List<Object?> get props => [];
}

class GameInitial extends GameState {
  const GameInitial();
}

class GameLoading extends GameState {
  const GameLoading();
}

class GameCreated extends GameState {
  final Game game;

  const GameCreated({required this.game});

  @override
  List<Object?> get props => [game];
}

class GameInProgress extends GameState {
  final Game game;

  const GameInProgress({required this.game});

  @override
  List<Object?> get props => [game];
}

class GameNightPhase extends GameState {
  final Game game;

  const GameNightPhase({required this.game});

  @override
  List<Object?> get props => [game];
}

class GameDayPhase extends GameState {
  final Game game;

  const GameDayPhase({required this.game});

  @override
  List<Object?> get props => [game];
}

class GameVotingPhase extends GameState {
  final Game game;

  const GameVotingPhase({required this.game});

  @override
  List<Object?> get props => [game];
}

class GameOver extends GameState {
  final Game game;

  const GameOver({required this.game});

  @override
  List<Object?> get props => [game];
}

class GameError extends GameState {
  final String message;

  const GameError({required this.message});

  @override
  List<Object?> get props => [message];
}
