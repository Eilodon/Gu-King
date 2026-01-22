/// Prey Entity System
/// Core prey types, states, and behavior data
/// Part of PREY CHAOS redesign

import 'package:equatable/equatable.dart';
import 'grid_point.dart';

/// All prey types in the game
enum PreyType {
  angryApple,
  zombieBurger,
  ninjaSushi,
  ghostPizza,
  goldenCake,
  boss, // 👹 BOSS
}

/// Prey lifecycle status
enum PreyStatus {
  active,
  eaten,
  despawned,
}

/// Prey emotional state affects behavior
enum PreyEmotion {
  angry,      // 😠 Default chase
  terrified,  // 😱 Run away (when snake Fury is active)
  desperate,  // 😰 Speed up (last prey alive)
  confused,   // 😵 Random move
}

/// Core prey entity with position, state, and behavior
class PreyEntity extends Equatable {
  final String id;
  final PreyType type;
  final GridPoint position;
  final PreyStatus status;
  final PreyEmotion emotion;
  final int spawnTick;
  final int health;
  final int maxHealth;

  const PreyEntity({
    required this.id,
    required this.type,
    required this.position,
    this.status = PreyStatus.active,
    this.emotion = PreyEmotion.angry,
    required this.spawnTick,
    this.health = 1,
    this.maxHealth = 1,
  });

  /// Check if this prey is a boss
  bool get isBoss => type == PreyType.boss;

  /// Create a copy with modified fields
  PreyEntity copyWith({
    GridPoint? position,
    PreyStatus? status,
    PreyEmotion? emotion,
    int? health,
  }) {
    return PreyEntity(
      id: id,
      type: type,
      position: position ?? this.position,
      status: status ?? this.status,
      emotion: emotion ?? this.emotion,
      spawnTick: spawnTick,
      health: health ?? this.health,
      maxHealth: maxHealth,
    );
  }

  /// Damage dealt to snake on contact
  int get damage => type == PreyType.boss ? 5 : (type == PreyType.zombieBurger ? 3 : 1);
  
  /// Score value when eaten
  int get scoreValue {
    switch (type) {
      case PreyType.boss: return 500;
      case PreyType.goldenCake: return 100;
      case PreyType.zombieBurger: return 30;
      case PreyType.ninjaSushi: return 20;
      default: return 10;
    }
  }
  
  /// Movement speed (ticks per move). Lower is faster.
  int get moveInterval {
    switch (type) {
      case PreyType.boss: return 6;        // Slower but deadly
      case PreyType.zombieBurger: return 8; // Slow tank
      case PreyType.ninjaSushi: return 3;   // Fast ninja
      case PreyType.goldenCake: return 3;   // Fast fleeing
      case PreyType.ghostPizza: return 7;   // Floaty ghost
      default: return 5;
    }
  }

  @override
  List<Object?> get props => [id, type, position, status, emotion, spawnTick, health];
}
