import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum Role { mafia, sheriff, doctor, civilian }

enum PlayerType { human, bot }

class Player extends Equatable {
  final String id;
  final String name;
  final Role role;
  final PlayerType type;
  final bool isAlive;
  final bool isProtected; // Doctor himoyasi
  final bool isInvestigated; // Sheriff tekshiruvi

  const Player({
    required this.id,
    required this.name,
    required this.role,
    required this.type,
    this.isAlive = true,
    this.isProtected = false,
    this.isInvestigated = false,
  });

  Player copyWith({
    String? id,
    String? name,
    Role? role,
    PlayerType? type,
    bool? isAlive,
    bool? isProtected,
    bool? isInvestigated,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      type: type ?? this.type,
      isAlive: isAlive ?? this.isAlive,
      isProtected: isProtected ?? this.isProtected,
      isInvestigated: isInvestigated ?? this.isInvestigated,
    );
  }

  bool get isMafia => role == Role.mafia;
  bool get isSheriff => role == Role.sheriff;
  bool get isDoctor => role == Role.doctor;
  bool get isCivilian => role == Role.civilian;
  bool get isBot => type == PlayerType.bot;
  bool get isHuman => type == PlayerType.human;

  String get roleDisplayName {
    switch (role) {
      case Role.mafia:
        return 'Mafia';
      case Role.sheriff:
        return 'Sheriff';
      case Role.doctor:
        return 'Doktor';
      case Role.civilian:
        return 'Oddiy odam';
    }
  }

  Color get roleColor {
    switch (role) {
      case Role.mafia:
        return const Color(0xFFD32F2F);
      case Role.sheriff:
        return const Color(0xFF1976D2);
      case Role.doctor:
        return const Color(0xFF388E3C);
      case Role.civilian:
        return const Color(0xFF757575);
    }
  }

  @override
  List<Object?> get props => [
    id,
    name,
    role,
    type,
    isAlive,
    isProtected,
    isInvestigated,
  ];
}
