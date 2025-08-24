import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/player.dart';
import '../bloc/game_bloc.dart';
import '../bloc/game_event.dart';
import '../bloc/game_state.dart';
import '../widgets/game_widgets.dart';

class GameScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<GameBloc, GameState>(
        listener: (context, state) {
          if (state is GameError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Xatolik: ${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is GameLoading) {
            return _buildLoadingScreen();
          }

          if (state is GameCreated) {
            return _buildLobbyScreen(context, state.game);
          }

          if (state is GameNightPhase) {
            return NightPhaseWidget(game: state.game);
          }

          if (state is GameDayPhase) {
            return DayPhaseWidget(game: state.game);
          }

          if (state is GameVotingPhase) {
            return VotingPhaseWidget(game: state.game);
          }

          if (state is GameOver) {
            return GameOverWidget(game: state.game);
          }

          return _buildErrorScreen();
        },
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.blue.shade900, Colors.blue.shade600],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 20),
            Text(
              'O\'yin tayyorlanmoqda...',
              style: TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLobbyScreen(BuildContext context, game) {
    final humanPlayer = game.humanPlayer;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.green.shade900, Colors.green.shade600],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              // Header
              Text(
                'O\'yin Tayyorlandi!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              SizedBox(height: 30),

              // Your role
              if (humanPlayer != null) ...[
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: humanPlayer.roleColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: humanPlayer.roleColor, width: 2),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _getRoleIcon(humanPlayer.role),
                        size: 60,
                        color: humanPlayer.roleColor,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Sizning rolingiz:',
                        style: TextStyle(fontSize: 16, color: Colors.white70),
                      ),
                      Text(
                        humanPlayer.roleDisplayName.toUpperCase(),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: humanPlayer.roleColor,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        _getRoleDescription(humanPlayer.role),
                        style: TextStyle(fontSize: 14, color: Colors.white70),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30),
              ],

              // Players list
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'O\'yinchilar (${game.players.length})',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 15),
                      Expanded(
                        child: ListView.builder(
                          itemCount: game.players.length,
                          itemBuilder: (context, index) {
                            final player = game.players[index];
                            return Container(
                              margin: EdgeInsets.only(bottom: 8),
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: player.isHuman
                                    ? Colors.blue.withOpacity(0.3)
                                    : Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    player.isHuman
                                        ? Icons.person
                                        : Icons.smart_toy,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    player.name,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                      fontWeight: player.isHuman
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                  if (player.isHuman) ...[
                                    SizedBox(width: 8),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.blue,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        'SIZ',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (player.isBot) ...[
                                    SizedBox(width: 8),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.purple,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        'BOT',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20),

              // Start button
              Container(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () {
                    context.read<GameBloc>().add(const StartGameEvent());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.green.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 5,
                  ),
                  child: Text(
                    'O\'YINNI BOSHLASH',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.red.shade900, Colors.red.shade600],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 80, color: Colors.white),
            SizedBox(height: 20),
            Text(
              'Xatolik yuz berdi',
              style: TextStyle(
                fontSize: 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getRoleIcon(role) {
    switch (role) {
      case Role.mafia:
        return Icons.dangerous;
      case Role.sheriff:
        return Icons.local_police;
      case Role.doctor:
        return Icons.local_hospital;
      case Role.civilian:
        return Icons.person;
      default:
        return Icons.person;
    }
  }

  String _getRoleDescription(role) {
    switch (role) {
      case Role.mafia:
        return 'Kechasi kimnidir o\'ldiring. Kunduzda o\'zingizni yashiring.';
      case Role.sheriff:
        return 'Kechasi kimnidir tekshiring. Mafia yoki yo\'qligini bilib oling.';
      case Role.doctor:
        return 'Kechasi kimnidir himoya qiling. Mafia hujumidan saqlang.';
      case Role.civilian:
        return 'Mafiyani toping va ovoz berish orqali chiqaring.';
      default:
        return '';
    }
  }
}
