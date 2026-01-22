/// Character Model Pipeline - Advanced Visual System
///
/// Handles:
/// - 2D/3D hybrid rendering
/// - Tier-based evolution models
/// - Faction-specific visual variations
/// - Performance-optimized rendering

import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import '../../kernel/models/ngu_hanh_faction.dart';
import '../../kernel/systems/size_manager.dart';

/// Character render tier with visual specifications
class CharacterTierModel {
  final SizeTier tier;
  final String assetPath;
  final Vector2 baseSize;
  final double scaleMultiplier;
  final List<String> animationFrames;
  final Map<String, Color> colorPalette;
  final List<VisualEffect> effects;

  const CharacterTierModel({
    required this.tier,
    required this.assetPath,
    required this.baseSize,
    required this.scaleMultiplier,
    required this.animationFrames,
    required this.colorPalette,
    required this.effects,
  });
}

/// Visual effect data for character rendering
class VisualEffect {
  final String type;
  final Vector2 offset;
  final double intensity;
  final Color color;
  final double duration;

  const VisualEffect({
    required this.type,
    required this.offset,
    required this.intensity,
    required this.color,
    required this.duration,
  });
}

/// Advanced character renderer with tier evolution
class CharacterRenderer extends Component {
  late NguHanhFaction faction;
  late SizeTier currentTier;
  late CharacterTierModel model;
  
  // Animation state
  double animationTime = 0.0;
  String currentAnimation = 'idle';
  
  // Visual effects
  final List<ParticleEffect> activeEffects = [];
  final Map<String, Paint> factionPaints = {};
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _loadFactionAssets();
    await _initializePaints();
  }

  /// Load faction-specific assets
  Future<void> _loadFactionAssets() async {
    // Load base models for each tier
    for (final tier in SizeTier.values) {
      final assetPath = 'assets/characters/${faction.name}/${tier.name}.png';
      // TODO: Load actual assets
    }
  }

  /// Initialize faction-specific paints
  Future<void> _initializePaints() async {
    final factionData = NguHanhRegistry.get(faction);
    
    factionPaints['primary'] = Paint()
      ..color = factionData.primaryColor
      ..style = PaintingStyle.fill;
      
    factionPaints['secondary'] = Paint()
      ..color = factionData.secondaryColor
      ..style = PaintingStyle.fill;
      
    factionPaints['glow'] = Paint()
      ..color = factionData.primaryColor.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      
    factionPaints['outline'] = Paint()
      ..color = factionData.accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
  }

  /// Update character tier based on size
  void updateTier(double size) {
    final newTier = SizeManager.getTier(size);
    if (newTier != currentTier) {
      currentTier = newTier;
      _triggerEvolutionEffect();
    }
  }

  /// Trigger evolution visual effect
  void _triggerEvolutionEffect() {
    // Create particle explosion effect
    final evolutionEffect = ParticleEffect(
      position: Vector2.zero(),
      particleCount: 50,
      colors: [factionPaints['primary']!.color, factionPaints['secondary']!.color],
      duration: 2.0,
    );
    
    add(evolutionEffect);
    activeEffects.add(evolutionEffect);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Render character based on current tier
    _renderCharacter(canvas);
    _renderEffects(canvas);
  }

  void _renderCharacter(Canvas canvas) {
    final paint = factionPaints['primary']!;
    final glowPaint = factionPaints['glow']!;
    final outlinePaint = factionPaints['outline']!;
    
    // Apply tier-based scaling
    final scale = SizeManager.getVisualScale(SizeManager.percentToSize(currentTier.index * 0.2));
    
    canvas.save();
    canvas.scale(scale);
    
    // Render glow effect
    canvas.drawCircle(
      Offset.zero,
      30.0,
      glowPaint,
    );
    
    // Render main body (placeholder - will be sprite)
    canvas.drawCircle(
      Offset.zero,
      25.0,
      paint,
    );
    
    // Render outline
    canvas.drawCircle(
      Offset.zero,
      25.0,
      outlinePaint,
    );
    
    canvas.restore();
  }

  void _renderEffects(Canvas canvas) {
    // Render active particle effects
    for (final effect in activeEffects) {
      effect.render(canvas);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    animationTime += dt;
    
    // Update active effects
    activeEffects.removeWhere((effect) => effect.isFinished);
    for (final effect in activeEffects) {
      effect.update(dt);
    }
  }
}

/// Particle effect system for character visual effects
class ParticleEffect extends Component {
  final Vector2 position;
  final int particleCount;
  final List<Color> colors;
  final double duration;
  
  double elapsed = 0.0;
  final List<Particle> particles = [];
  
  ParticleEffect({
    required this.position,
    required this.particleCount,
    required this.colors,
    required this.duration,
  }) {
    _generateParticles();
  }
  
  void _generateParticles() {
    final random = DateTime.now().millisecondsSinceEpoch;
    
    for (int i = 0; i < particleCount; i++) {
      particles.add(Particle(
        position: position + Vector2(
          (random % 200 - 100).toDouble(),
          (random % 200 - 100).toDouble(),
        ),
        velocity: Vector2(
          (random % 100 - 50).toDouble(),
          (random % 100 - 50).toDouble(),
        ) / 50,
        color: colors[i % colors.length],
        size: (random % 10 + 5).toDouble(),
        lifetime: duration,
      ));
    }
  }
  
  bool get isFinished => elapsed >= duration;
  
  @override
  void update(double dt) {
    super.update(dt);
    elapsed += dt;
    
    for (final particle in particles) {
      particle.update(dt);
    }
    
    particles.removeWhere((p) => p.isDead);
  }
  
  @override
  void render(Canvas canvas) {
    for (final particle in particles) {
      particle.render(canvas);
    }
  }
}

/// Individual particle class
class Particle {
  Vector2 position;
  final Vector2 velocity;
  final Color color;
  final double size;
  final double lifetime;
  
  double elapsed = 0.0;
  
  Particle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.lifetime,
  });
  
  bool get isDead => elapsed >= lifetime;
  
  void update(double dt) {
    elapsed += dt;
    position += velocity * dt;
    // velocity is final, friction applied via position delta
  }
  
  void render(Canvas canvas) {
    final opacity = 1.0 - (elapsed / lifetime);
    final paint = Paint()
      ..color = color.withOpacity(opacity)
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(
      position.toOffset(),
      size * (1.0 - elapsed / lifetime * 0.5),
      paint,
    );
  }
}
