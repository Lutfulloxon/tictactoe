import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/game.dart';
import '../../domain/entities/player.dart';
import '../bloc/game_bloc.dart';
import '../bloc/game_event.dart';

class NightPhaseWidget extends StatelessWidget {
  final Game game;

  const NightPhaseWidget({Key? key, required this.game}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final humanPlayer = game.humanPlayer;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.indigo.shade900,
            Colors.purple.shade900,
            Colors.black,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // Header
              _buildPhaseHeader(),

              SizedBox(height: 20),

              // Your role
              if (humanPlayer != null) ...[
                _buildRoleCard(humanPlayer),
                SizedBox(height: 20),
              ],

              // Action section
              if (humanPlayer != null) ...[
                _buildActionSection(context, humanPlayer),
                SizedBox(height: 20),
              ],

              Spacer(),

              // Players status
              _buildPlayersStatus(),

              SizedBox(height: 20),

              // Game log
              _buildGameLog(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhaseHeader() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.indigo.shade800,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.nightlight_round, size: 40, color: Colors.white),
              SizedBox(width: 10),
              Text(
                'KECHA',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '${game.dayNumber}-kun • ${game.timeRemaining} soniya qoldi',
            style: TextStyle(fontSize: 16, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCard(Player player) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: player.roleColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: player.roleColor, width: 2),
      ),
      child: Row(
        children: [
          Icon(_getRoleIcon(player.role), size: 40, color: player.roleColor),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sizning rolingiz:',
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),
                Text(
                  player.roleDisplayName.toUpperCase(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: player.roleColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionSection(BuildContext context, Player humanPlayer) {
    switch (humanPlayer.role) {
      case Role.mafia:
        return _buildMafiaActions(context);
      case Role.doctor:
        return _buildDoctorActions(context);
      case Role.sheriff:
        return _buildSheriffActions(context);
      case Role.civilian:
        return _buildCivilianWaiting();
    }
  }

  Widget _buildMafiaActions(BuildContext context) {
    final targets = game.alivePlayers
        .where((p) => !p.isMafia && p.isHuman == false)
        .toList();

    // Add human player if they're not mafia
    final humanPlayer = game.humanPlayer;
    if (humanPlayer != null && !humanPlayer.isMafia) {
      targets.insert(0, humanPlayer);
    }

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade900.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red, width: 2),
      ),
      child: Column(
        children: [
          Text(
            '🔪 Kimni o\'ldirmoqchisiz?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red.shade300,
            ),
          ),
          SizedBox(height: 15),
          ...targets.map(
            (target) => Container(
              width: double.infinity,
              margin: EdgeInsets.only(bottom: 8),
              child: ElevatedButton(
                onPressed: () {
                  context.read<GameBloc>().add(
                    PerformNightActionEvent(
                      actionType: 'kill',
                      targetId: target.id,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
                child: Row(
                  children: [
                    Icon(target.isBot ? Icons.smart_toy : Icons.person),
                    SizedBox(width: 10),
                    Text(target.name),
                    if (target.isBot) ...[SizedBox(width: 8), _buildBotBadge()],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorActions(BuildContext context) {
    final targets = game.alivePlayers.toList();

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade900.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green, width: 2),
      ),
      child: Column(
        children: [
          Text(
            '🏥 Kimni himoya qilmoqchisiz?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade300,
            ),
          ),
          SizedBox(height: 15),
          ...targets.map(
            (target) => Container(
              width: double.infinity,
              margin: EdgeInsets.only(bottom: 8),
              child: ElevatedButton(
                onPressed: () {
                  context.read<GameBloc>().add(
                    PerformNightActionEvent(
                      actionType: 'heal',
                      targetId: target.id,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
                child: Row(
                  children: [
                    Icon(target.isBot ? Icons.smart_toy : Icons.person),
                    SizedBox(width: 10),
                    Text(target.name),
                    if (target.isHuman) Text(' (O\'zingiz)'),
                    if (target.isBot) ...[SizedBox(width: 8), _buildBotBadge()],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSheriffActions(BuildContext context) {
    final targets = game.alivePlayers
        .where((p) => p.id != game.humanPlayer?.id && !p.isInvestigated)
        .toList();

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade900.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue, width: 2),
      ),
      child: Column(
        children: [
          Text(
            '🔍 Kimni tekshirmoqchisiz?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade300,
            ),
          ),
          SizedBox(height: 15),
          ...targets.map(
            (target) => Container(
              width: double.infinity,
              margin: EdgeInsets.only(bottom: 8),
              child: ElevatedButton(
                onPressed: () {
                  context.read<GameBloc>().add(
                    PerformNightActionEvent(
                      actionType: 'investigate',
                      targetId: target.id,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
                child: Row(
                  children: [
                    Icon(target.isBot ? Icons.smart_toy : Icons.person),
                    SizedBox(width: 10),
                    Text(target.name),
                    if (target.isBot) ...[SizedBox(width: 8), _buildBotBadge()],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCivilianWaiting() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade800.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey, width: 2),
      ),
      child: Column(
        children: [
          Icon(Icons.bedtime, size: 50, color: Colors.grey.shade400),
          SizedBox(height: 15),
          Text(
            'Siz oddiy fuqarosiz',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade300,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Kechasi hech qanday vazifa yo\'q.\nBoshqalar o\'z ishlarini bajarishini kuting.',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPlayersStatus() {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            'O\'yinchilar holati',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatusItem(
                'Tirik',
                game.alivePlayers.length.toString(),
                Colors.green,
              ),
              _buildStatusItem(
                'O\'lgan',
                game.deadPlayers.length.toString(),
                Colors.red,
              ),
              _buildStatusItem('Kun', game.dayNumber.toString(), Colors.orange),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }

  Widget _buildGameLog() {
    return Container(
      height: 80,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'O\'yin jurnali:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 5),
          Expanded(
            child: ListView.builder(
              reverse: true,
              itemCount: game.gameLog.length,
              itemBuilder: (context, index) {
                final log = game.gameLog[game.gameLog.length - 1 - index];
                return Text(
                  '• ${_formatLogMessage(log)}',
                  style: TextStyle(fontSize: 11, color: Colors.white70),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBotBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
    );
  }

  IconData _getRoleIcon(Role role) {
    switch (role) {
      case Role.mafia:
        return Icons.dangerous;
      case Role.sheriff:
        return Icons.local_police;
      case Role.doctor:
        return Icons.local_hospital;
      case Role.civilian:
        return Icons.person;
    }
  }

  String _formatLogMessage(GameAction log) {
    final player = game.players.where((p) => p.id == log.playerId).firstOrNull;
    final playerName = player?.name ?? 'Unknown';

    switch (log.actionType) {
      case 'kill':
        return '$playerName hujum qildi';
      case 'heal':
        return '$playerName himoya qildi';
      case 'investigate':
        return '$playerName tekshirdi';
      case 'vote':
        return '$playerName ovoz berdi';
      case 'speak':
        return '$playerName: ${log.message ?? ''}';
      default:
        return '$playerName harakat qildi';
    }
  }
}

// Day Phase Widget
class DayPhaseWidget extends StatelessWidget {
  final Game game;

  const DayPhaseWidget({Key? key, required this.game}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final humanPlayer = game.humanPlayer;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.orange.shade800,
            Colors.orange.shade600,
            Colors.yellow.shade700,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // Header
              _buildPhaseHeader(),

              SizedBox(height: 20),

              // Night results
              if (game.killedPlayerId != null) ...[
                _buildNightResults(),
                SizedBox(height: 20),
              ],

              // Your role reminder
              if (humanPlayer != null) ...[
                _buildRoleReminder(humanPlayer),
                SizedBox(height: 20),
              ],

              // Discussion area
              _buildDiscussionArea(),

              SizedBox(height: 20),

              // Chat messages
              Expanded(child: _buildChatArea()),

              SizedBox(height: 20),

              // Chat input
              _buildChatInput(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhaseHeader() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade800,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wb_sunny, size: 40, color: Colors.white),
              SizedBox(width: 10),
              Text(
                'KUN - MUHOKAMA',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '${game.dayNumber}-kun • ${game.timeRemaining} soniya qoldi',
            style: TextStyle(fontSize: 16, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildNightResults() {
    final killedPlayer = game.players
        .where((p) => p.id == game.killedPlayerId)
        .firstOrNull;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red),
      ),
      child: Column(
        children: [
          Icon(Icons.warning, size: 40, color: Colors.red.shade700),
          SizedBox(height: 10),
          Text(
            '🌙 Tunda nima bo\'ldi:',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red.shade800,
            ),
          ),
          SizedBox(height: 8),
          if (killedPlayer != null) ...[
            Text(
              '💀 ${killedPlayer.name} o\'ldirildi!',
              style: TextStyle(
                fontSize: 16,
                color: Colors.red.shade700,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Rol: ${killedPlayer.roleDisplayName}',
              style: TextStyle(fontSize: 14, color: Colors.red.shade600),
            ),
          ] else ...[
            Text(
              '🛡️ Hech kim o\'lmadi (himoya qilindi)',
              style: TextStyle(
                fontSize: 16,
                color: Colors.green.shade700,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRoleReminder(Player player) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: player.roleColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: player.roleColor),
      ),
      child: Row(
        children: [
          Icon(_getRoleIcon(player.role), color: player.roleColor, size: 24),
          SizedBox(width: 10),
          Text(
            'Sizning rolingiz: ${player.roleDisplayName}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: player.roleColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscussionArea() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(Icons.forum, size: 40, color: Colors.blue.shade700),
          SizedBox(height: 10),
          Text(
            'Muhokama Vaqti',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Kim Mafia ekanligini muhokama qiling.\nKeyingi bosqichda ovoz berasiz.',
            style: TextStyle(fontSize: 14, color: Colors.blue.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildChatArea() {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chat:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: game.chatMessages.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: EdgeInsets.only(bottom: 4),
                  child: Text(
                    game.chatMessages[index],
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatInput(BuildContext context) {
    final controller = TextEditingController();

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Xabar yozing...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),
        SizedBox(width: 8),
        FloatingActionButton(
          onPressed: () {
            if (controller.text.trim().isNotEmpty) {
              context.read<GameBloc>().add(
                SendChatMessageEvent(message: controller.text.trim()),
              );
              controller.clear();
            }
          },
          backgroundColor: Colors.orange.shade700,
          child: Icon(Icons.send, color: Colors.white),
          mini: true,
        ),
      ],
    );
  }

  IconData _getRoleIcon(Role role) {
    switch (role) {
      case Role.mafia:
        return Icons.dangerous;
      case Role.sheriff:
        return Icons.local_police;
      case Role.doctor:
        return Icons.local_hospital;
      case Role.civilian:
        return Icons.person;
    }
  }
}

// Voting Phase Widget
class VotingPhaseWidget extends StatelessWidget {
  final Game game;

  const VotingPhaseWidget({Key? key, required this.game}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final humanPlayer = game.humanPlayer;
    final hasVoted =
        humanPlayer != null && game.votes.containsKey(humanPlayer.id);
    final candidates = game.alivePlayers
        .where((p) => p.id != humanPlayer?.id)
        .toList();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.red.shade900,
            Colors.red.shade700,
            Colors.red.shade500,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // Header
              _buildPhaseHeader(),

              SizedBox(height: 20),

              // Your role reminder
              if (humanPlayer != null) ...[
                _buildRoleReminder(humanPlayer),
                SizedBox(height: 20),
              ],

              // Voting section
              if (hasVoted) ...[
                _buildVotedSection(),
              ] else ...[
                _buildVotingSection(context, candidates),
              ],

              SizedBox(height: 20),

              // Vote count
              _buildVoteCount(),

              Spacer(),

              // Players status
              _buildPlayersStatus(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhaseHeader() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade800,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.how_to_vote, size: 40, color: Colors.white),
              SizedBox(width: 10),
              Text(
                'OVOZ BERISH',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '${game.dayNumber}-kun • ${game.timeRemaining} soniya qoldi',
            style: TextStyle(fontSize: 16, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleReminder(Player player) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: player.roleColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: player.roleColor),
      ),
      child: Row(
        children: [
          Icon(_getRoleIcon(player.role), color: player.roleColor, size: 24),
          SizedBox(width: 10),
          Text(
            'Sizning rolingiz: ${player.roleDisplayName}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: player.roleColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVotedSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green),
      ),
      child: Column(
        children: [
          Icon(Icons.check_circle, size: 50, color: Colors.green.shade700),
          SizedBox(height: 15),
          Text(
            'Siz ovoz berdingiz!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Boshqalar ovoz berishini kuting...',
            style: TextStyle(fontSize: 14, color: Colors.green.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildVotingSection(BuildContext context, List<Player> candidates) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange),
      ),
      child: Column(
        children: [
          Text(
            '🗳️ Kim Mafia deb o\'ylaysiz?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.orange.shade800,
            ),
          ),
          SizedBox(height: 15),
          ...candidates.map(
            (candidate) => Container(
              width: double.infinity,
              margin: EdgeInsets.only(bottom: 8),
              child: ElevatedButton(
                onPressed: () {
                  context.read<GameBloc>().add(
                    CastVoteEvent(targetId: candidate.id),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
                child: Row(
                  children: [
                    Icon(candidate.isBot ? Icons.smart_toy : Icons.person),
                    SizedBox(width: 10),
                    Text(candidate.name),
                    if (candidate.isBot) ...[
                      SizedBox(width: 8),
                      _buildBotBadge(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoteCount() {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Ovoz berdi: ${game.votes.length}/${game.alivePlayers.length}',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade800,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildPlayersStatus() {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            'O\'yinchilar holati',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatusItem(
                'Tirik',
                game.alivePlayers.length.toString(),
                Colors.green,
              ),
              _buildStatusItem(
                'O\'lgan',
                game.deadPlayers.length.toString(),
                Colors.red,
              ),
              _buildStatusItem('Kun', game.dayNumber.toString(), Colors.orange),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }

  Widget _buildBotBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
    );
  }

  IconData _getRoleIcon(Role role) {
    switch (role) {
      case Role.mafia:
        return Icons.dangerous;
      case Role.sheriff:
        return Icons.local_police;
      case Role.doctor:
        return Icons.local_hospital;
      case Role.civilian:
        return Icons.person;
    }
  }
}

// Game Over Widget
class GameOverWidget extends StatelessWidget {
  final Game game;

  const GameOverWidget({Key? key, required this.game}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMafiaWin = game.result == GameResult.mafiaWins;
    final humanPlayer = game.humanPlayer;
    final humanWon = _didHumanWin(humanPlayer, isMafiaWin);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isMafiaWin
              ? [Colors.red.shade900, Colors.red.shade600]
              : [Colors.green.shade900, Colors.green.shade600],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              // Game Over Header
              _buildGameOverHeader(isMafiaWin),

              SizedBox(height: 30),

              // Your result
              if (humanPlayer != null) ...[
                _buildHumanResult(humanPlayer, humanWon),
                SizedBox(height: 30),
              ],

              // All players reveal
              Expanded(child: _buildPlayersReveal()),

              SizedBox(height: 30),

              // Game stats
              _buildGameStats(),

              SizedBox(height: 30),

              // Action buttons
              _buildActionButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameOverHeader(bool isMafiaWin) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(
            isMafiaWin ? Icons.dangerous : Icons.emoji_events,
            size: 80,
            color: Colors.white,
          ),
          SizedBox(height: 15),
          Text(
            'O\'YIN TUGADI!',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 10),
          Text(
            isMafiaWin ? '😈 MAFIA YUTDI!' : '🎉 FUQAROLAR YUTDI!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 10),
          Text(
            isMafiaWin
                ? 'Mafia barcha fuqarolarni yo\'q qildi'
                : 'Barcha mafia a\'zolari topildi',
            style: TextStyle(fontSize: 16, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHumanResult(Player humanPlayer, bool humanWon) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: humanWon
            ? Colors.green.withOpacity(0.2)
            : Colors.red.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: humanWon ? Colors.green : Colors.red,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Icon(
            humanWon ? Icons.emoji_events : Icons.sentiment_dissatisfied,
            size: 50,
            color: humanWon ? Colors.green : Colors.red,
          ),
          SizedBox(height: 10),
          Text(
            humanWon ? 'SIZ YUTDINGIZ!' : 'SIZ YUTQAZDINGIZ!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: humanWon ? Colors.green : Colors.red,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Sizning rolingiz: ${humanPlayer.roleDisplayName}',
            style: TextStyle(
              fontSize: 16,
              color: humanPlayer.roleColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayersReveal() {
    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(
            'Barcha o\'yinchilar va ularning rollari:',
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
                    color: player.roleColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: player.roleColor),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _getRoleIcon(player.role),
                        color: player.roleColor,
                        size: 24,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  player.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 8),
                                if (player.isHuman) ...[
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue,
                                      borderRadius: BorderRadius.circular(8),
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
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.purple,
                                      borderRadius: BorderRadius.circular(8),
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
                            Text(
                              player.roleDisplayName,
                              style: TextStyle(
                                fontSize: 14,
                                color: player.roleColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        player.isAlive ? Icons.favorite : Icons.heart_broken,
                        color: player.isAlive ? Colors.green : Colors.red,
                        size: 20,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameStats() {
    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem('Kunlar', game.dayNumber.toString()),
          _buildStatItem('Jami o\'yinchilar', game.players.length.toString()),
          _buildStatItem(
            'Tirik qolganlar',
            game.alivePlayers.length.toString(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              context.read<GameBloc>().add(const ResetGameEvent());
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.grey.shade800,
              padding: EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Text(
              'BOSH SAHIFA',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        SizedBox(width: 15),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              context.read<GameBloc>().add(
                CreateGameEvent(totalPlayers: game.players.length),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange.shade700,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Text(
              'QAYTA O\'YNASH',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  bool _didHumanWin(Player? humanPlayer, bool isMafiaWin) {
    if (humanPlayer == null) return false;

    if (humanPlayer.isMafia) {
      return isMafiaWin;
    } else {
      return !isMafiaWin;
    }
  }

  IconData _getRoleIcon(Role role) {
    switch (role) {
      case Role.mafia:
        return Icons.dangerous;
      case Role.sheriff:
        return Icons.local_police;
      case Role.doctor:
        return Icons.local_hospital;
      case Role.civilian:
        return Icons.person;
    }
  }
}
