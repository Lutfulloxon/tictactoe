import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/game.dart';
import '../../domain/entities/player.dart';
import '../../domain/usecases/game_usecase.dart';
import 'game_event.dart';
import 'game_state.dart';

class GameBloc extends Bloc<GameEvent, GameState> {
  final GameUsecase gameUsecase;
  Timer? _timer;
  Game? _currentGame;

  GameBloc({required this.gameUsecase}) : super(const GameInitial()) {
    on<CreateGameEvent>(_onCreateGame);
    on<StartGameEvent>(_onStartGame);
    on<NextPhaseEvent>(_onNextPhase);
    on<PerformNightActionEvent>(_onPerformNightAction);
    on<CastVoteEvent>(_onCastVote);
    on<SendChatMessageEvent>(_onSendChatMessage);
    on<ProcessBotActionsEvent>(_onProcessBotActions);
    on<TimerTickEvent>(_onTimerTick);
    on<ResetGameEvent>(_onResetGame);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  Future<void> _onCreateGame(CreateGameEvent event, Emitter<GameState> emit) async {
    try {
      emit(const GameLoading());
      
      final game = await gameUsecase.createNewGame(event.totalPlayers);
      _currentGame = game;
      
      emit(GameCreated(game: game));
      print('🎮 [GameBloc] Game created with ${game.players.length} players');
      
    } catch (e) {
      emit(GameError(message: e.toString()));
    }
  }

  Future<void> _onStartGame(StartGameEvent event, Emitter<GameState> emit) async {
    try {
      if (_currentGame == null) return;
      
      emit(const GameLoading());
      
      final game = await gameUsecase.startGame(_currentGame!);
      _currentGame = game;
      
      _startTimer();
      _emitPhaseState(emit, game);
      
      // Start bot actions for night phase
      add(const ProcessBotActionsEvent());
      
    } catch (e) {
      emit(GameError(message: e.toString()));
    }
  }

  Future<void> _onNextPhase(NextPhaseEvent event, Emitter<GameState> emit) async {
    try {
      if (_currentGame == null) return;
      
      _timer?.cancel();
      
      final game = await gameUsecase.nextPhase(_currentGame!);
      _currentGame = game;
      
      if (game.isGameOver) {
        emit(GameOver(game: game));
        return;
      }
      
      _startTimer();
      _emitPhaseState(emit, game);
      
      // Start bot actions for new phase
      add(const ProcessBotActionsEvent());
      
    } catch (e) {
      emit(GameError(message: e.toString()));
    }
  }

  Future<void> _onPerformNightAction(
    PerformNightActionEvent event,
    Emitter<GameState> emit,
  ) async {
    try {
      if (_currentGame == null) return;
      
      final humanPlayer = _currentGame!.humanPlayer;
      if (humanPlayer == null) return;
      
      final game = await gameUsecase.performPlayerAction(
        _currentGame!,
        humanPlayer.id,
        event.actionType,
        event.targetId,
      );
      
      _currentGame = game;
      _emitPhaseState(emit, game);
      
    } catch (e) {
      emit(GameError(message: e.toString()));
    }
  }

  Future<void> _onCastVote(CastVoteEvent event, Emitter<GameState> emit) async {
    try {
      if (_currentGame == null) return;
      
      final humanPlayer = _currentGame!.humanPlayer;
      if (humanPlayer == null) return;
      
      final game = await gameUsecase.castVote(
        _currentGame!,
        humanPlayer.id,
        event.targetId,
      );
      
      _currentGame = game;
      _emitPhaseState(emit, game);
      
    } catch (e) {
      emit(GameError(message: e.toString()));
    }
  }

  Future<void> _onSendChatMessage(
    SendChatMessageEvent event,
    Emitter<GameState> emit,
  ) async {
    try {
      if (_currentGame == null) return;
      
      final humanPlayer = _currentGame!.humanPlayer;
      if (humanPlayer == null) return;
      
      final game = await gameUsecase.sendChatMessage(
        _currentGame!,
        humanPlayer.id,
        event.message,
      );
      
      _currentGame = game;
      _emitPhaseState(emit, game);
      
    } catch (e) {
      emit(GameError(message: e.toString()));
    }
  }

  Future<void> _onProcessBotActions(
    ProcessBotActionsEvent event,
    Emitter<GameState> emit,
  ) async {
    try {
      if (_currentGame == null) return;
      
      // Small delay before bot actions
      await Future.delayed(const Duration(seconds: 1));
      
      final game = await gameUsecase.processBotActions(_currentGame!);
      _currentGame = game;
      
      _emitPhaseState(emit, game);
      
    } catch (e) {
      emit(GameError(message: e.toString()));
    }
  }

  void _onTimerTick(TimerTickEvent event, Emitter<GameState> emit) {
    if (_currentGame == null) return;
    
    final timeRemaining = _currentGame!.timeRemaining - 1;
    
    if (timeRemaining <= 0) {
      add(const NextPhaseEvent());
    } else {
      _currentGame = _currentGame!.copyWith(timeRemaining: timeRemaining);
      _emitPhaseState(emit, _currentGame!);
    }
  }

  void _onResetGame(ResetGameEvent event, Emitter<GameState> emit) {
    _timer?.cancel();
    _currentGame = null;
    emit(const GameInitial());
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      add(const TimerTickEvent());
    });
  }

  void _emitPhaseState(Emitter<GameState> emit, Game game) {
    switch (game.currentPhase) {
      case GamePhase.lobby:
        emit(GameCreated(game: game));
        break;
      case GamePhase.night:
        emit(GameNightPhase(game: game));
        break;
      case GamePhase.day:
        emit(GameDayPhase(game: game));
        break;
      case GamePhase.voting:
        emit(GameVotingPhase(game: game));
        break;
      case GamePhase.gameOver:
        emit(GameOver(game: game));
        break;
    }
  }
}
