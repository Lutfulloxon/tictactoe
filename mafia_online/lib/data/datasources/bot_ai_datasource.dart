import 'dart:math';
import '../../domain/entities/game.dart';
import '../../domain/entities/player.dart';

class BotAiDataSource {
  final Random _random = Random();

  // Bot ismlari
  static const List<String> _botNames = [
    'Aziz', 'Malika', 'Bobur', 'Nigora', 'Sardor', 'Gulnora',
    'Jasur', 'Feruza', 'Otabek', 'Madina', 'Bekzod', 'Sevara',
    'Jamshid', 'Dilnoza', 'Rustam', 'Kamola', 'Sherzod', 'Nilufar',
    'Farrux', 'Zarina', 'Nodir', 'Yulduz', 'Akmal', 'Shahnoza',
  ];

  String getRandomBotName() {
    return _botNames[_random.nextInt(_botNames.length)];
  }

  List<GameAction> getBotNightActions(Game game) {
    print('🌙 [BotAI] Generating night actions for day ${game.dayNumber}');
    
    List<GameAction> actions = [];
    final aliveBots = game.alivePlayers.where((p) => p.isBot).toList();

    for (final bot in aliveBots) {
      GameAction? action;
      
      switch (bot.role) {
        case Role.mafia:
          action = _getMafiaAction(game, bot);
          break;
        case Role.doctor:
          action = _getDoctorAction(game, bot);
          break;
        case Role.sheriff:
          action = _getSheriffAction(game, bot);
          break;
        case Role.civilian:
          // Civilians don't act at night
          break;
      }
      
      if (action != null) {
        actions.add(action);
        print('🤖 [BotAI] ${bot.name} (${bot.roleDisplayName}) -> ${action.actionType} ${action.targetId ?? ''}');
      }
    }

    return actions;
  }

  GameAction? _getMafiaAction(Game game, Player mafiaBot) {
    final targets = game.alivePlayers
        .where((p) => !p.isMafia && p.id != mafiaBot.id)
        .toList();
    
    if (targets.isEmpty) return null;

    Player target;
    
    if (game.dayNumber == 1) {
      // First night: random target
      target = targets[_random.nextInt(targets.length)];
    } else {
      // Strategic targeting
      // Priority: Sheriff > Doctor > Others
      final sheriff = targets.where((p) => p.isSheriff).firstOrNull;
      final doctor = targets.where((p) => p.isDoctor).firstOrNull;
      
      if (sheriff != null && _random.nextDouble() < 0.7) {
        target = sheriff;
      } else if (doctor != null && _random.nextDouble() < 0.5) {
        target = doctor;
      } else {
        target = targets[_random.nextInt(targets.length)];
      }
    }

    return GameAction(
      playerId: mafiaBot.id,
      targetId: target.id,
      actionType: 'kill',
      timestamp: DateTime.now(),
    );
  }

  GameAction? _getDoctorAction(Game game, Player doctorBot) {
    final targets = game.alivePlayers.toList();
    
    if (targets.isEmpty) return null;

    Player target;
    
    if (game.dayNumber == 1) {
      // First night: protect random player (including self)
      target = targets[_random.nextInt(targets.length)];
    } else {
      // Strategic protection
      // Priority: Self > Sheriff > Random
      if (_random.nextDouble() < 0.4) {
        target = doctorBot; // Protect self
      } else {
        final sheriff = targets.where((p) => p.isSheriff).firstOrNull;
        if (sheriff != null && _random.nextDouble() < 0.6) {
          target = sheriff;
        } else {
          target = targets[_random.nextInt(targets.length)];
        }
      }
    }

    return GameAction(
      playerId: doctorBot.id,
      targetId: target.id,
      actionType: 'heal',
      timestamp: DateTime.now(),
    );
  }

  GameAction? _getSheriffAction(Game game, Player sheriffBot) {
    final targets = game.alivePlayers
        .where((p) => p.id != sheriffBot.id && !p.isInvestigated)
        .toList();
    
    if (targets.isEmpty) return null;

    // Random investigation
    final target = targets[_random.nextInt(targets.length)];

    return GameAction(
      playerId: sheriffBot.id,
      targetId: target.id,
      actionType: 'investigate',
      timestamp: DateTime.now(),
    );
  }

  List<GameAction> getBotVotingActions(Game game) {
    print('🗳️ [BotAI] Generating voting actions');
    
    List<GameAction> actions = [];
    final aliveBots = game.alivePlayers.where((p) => p.isBot).toList();
    final votingTargets = game.alivePlayers.toList();

    for (final bot in aliveBots) {
      final availableTargets = votingTargets.where((p) => p.id != bot.id).toList();
      if (availableTargets.isEmpty) continue;

      Player target;
      
      if (bot.isMafia) {
        // Mafia votes strategically
        target = _getMafiaVotingTarget(game, bot, availableTargets);
      } else {
        // Civilians vote more randomly
        target = _getCivilianVotingTarget(game, bot, availableTargets);
      }

      actions.add(GameAction(
        playerId: bot.id,
        targetId: target.id,
        actionType: 'vote',
        timestamp: DateTime.now(),
      ));
      
      print('🗳️ [BotAI] ${bot.name} votes for ${target.name}');
    }

    return actions;
  }

  Player _getMafiaVotingTarget(Game game, Player mafiaBot, List<Player> targets) {
    // Mafia tries to vote out non-mafia players
    final nonMafiaTargets = targets.where((p) => !p.isMafia).toList();
    
    if (nonMafiaTargets.isNotEmpty) {
      // Prefer sheriff or doctor if known
      final sheriff = nonMafiaTargets.where((p) => p.isSheriff).firstOrNull;
      if (sheriff != null && _random.nextDouble() < 0.8) {
        return sheriff;
      }
      
      return nonMafiaTargets[_random.nextInt(nonMafiaTargets.length)];
    }
    
    return targets[_random.nextInt(targets.length)];
  }

  Player _getCivilianVotingTarget(Game game, Player civilianBot, List<Player> targets) {
    // Civilians vote more randomly, but avoid known good players
    if (civilianBot.isSheriff && game.investigationResult != null) {
      // Sheriff knows who is mafia from investigation
      final investigatedPlayer = game.players
          .where((p) => p.id == game.investigationResult)
          .firstOrNull;
      
      if (investigatedPlayer != null && investigatedPlayer.isMafia) {
        return investigatedPlayer;
      }
    }
    
    return targets[_random.nextInt(targets.length)];
  }

  List<GameAction> getBotChatActions(Game game) {
    print('💬 [BotAI] Generating chat messages');
    
    List<GameAction> actions = [];
    final aliveBots = game.alivePlayers.where((p) => p.isBot).toList();
    
    // Only some bots speak each day
    final speakingBots = aliveBots.where((_) => _random.nextDouble() < 0.6).toList();
    
    for (final bot in speakingBots) {
      final message = _generateChatMessage(game, bot);
      
      actions.add(GameAction(
        playerId: bot.id,
        actionType: 'speak',
        message: message,
        timestamp: DateTime.now(),
      ));
    }
    
    return actions;
  }

  String _generateChatMessage(Game game, Player bot) {
    final messages = <String>[];
    
    if (bot.isMafia) {
      messages.addAll([
        'Menimcha, kecha kimdir g\'alati harakat qildi',
        'Bizga ehtiyot bo\'lish kerak',
        'Kim mafia bo\'lishi mumkin?',
        'Mafiya bizni aldamoqchi',
        'Shubhali odamlar bor',
      ]);
    } else {
      messages.addAll([
        'Mafiyani topishimiz kerak!',
        'Kim shubhali ko\'rinadi?',
        'Kecha nima bo\'ldi?',
        'Ehtiyot bo\'laylik',
        'Mafiya orasimizda',
        'Kimga ishonish mumkin?',
        'Ovoz berishda diqqatli bo\'laylik',
      ]);
    }
    
    if (game.killedPlayerId != null) {
      final killedPlayer = game.players
          .where((p) => p.id == game.killedPlayerId)
          .firstOrNull;
      
      if (killedPlayer != null) {
        messages.addAll([
          '${killedPlayer.name}ni yo\'qotdik...',
          'Nega ${killedPlayer.name}ni o\'ldirishdi?',
          '${killedPlayer.name} yaxshi odam edi',
        ]);
      }
    }
    
    return messages[_random.nextInt(messages.length)];
  }
}
