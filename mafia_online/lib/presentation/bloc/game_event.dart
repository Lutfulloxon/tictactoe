import 'package:equatable/equatable.dart';

abstract class GameEvent extends Equatable {
  const GameEvent();

  @override
  List<Object?> get props => [];
}

class CreateGameEvent extends GameEvent {
  final int totalPlayers;

  const CreateGameEvent({required this.totalPlayers});

  @override
  List<Object?> get props => [totalPlayers];
}

class StartGameEvent extends GameEvent {
  const StartGameEvent();
}

class NextPhaseEvent extends GameEvent {
  const NextPhaseEvent();
}

class PerformNightActionEvent extends GameEvent {
  final String actionType;
  final String? targetId;

  const PerformNightActionEvent({
    required this.actionType,
    this.targetId,
  });

  @override
  List<Object?> get props => [actionType, targetId];
}

class CastVoteEvent extends GameEvent {
  final String targetId;

  const CastVoteEvent({required this.targetId});

  @override
  List<Object?> get props => [targetId];
}

class SendChatMessageEvent extends GameEvent {
  final String message;

  const SendChatMessageEvent({required this.message});

  @override
  List<Object?> get props => [message];
}

class ProcessBotActionsEvent extends GameEvent {
  const ProcessBotActionsEvent();
}

class TimerTickEvent extends GameEvent {
  const TimerTickEvent();
}

class ResetGameEvent extends GameEvent {
  const ResetGameEvent();
}
