/// Advanced Particle System Architecture - Performance Optimized
///
/// Features:
/// - Object pooling for performance
/// - GPU-accelerated rendering
/// - Faction-specific particle behaviors
/// - Environmental interaction
/// - Spatial culling for optimization

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import '../../kernel/models/ngu_hanh_faction.dart';

/// Particle system configuration
class ParticleSystemConfig {
  final int maxParticles;
  final double spawnRate;
  final double particleLifetime;
  final Vector2? gravity;
  final double fadeRate;
  final bool enableCollisions;
  final bool enableSpatialCulling;

  const ParticleSystemConfig({
    this.maxParticles = 1000,
    this.spawnRate = 60.0,
    this.particleLifetime = 2.0,
    this.gravity,
    this.fadeRate = 1.0,
    this.enableCollisions = true,
    this.enableSpatialCulling = true,
  });
}

/// Particle types with unique behaviors
enum ParticleType {
  fire,
  water,
  earth,
  metal,
  wood,
  lightning,
  smoke,
  explosion,
  heal,
  poison,
}

/// Individual particle with physics
class Particle {
  Vector2 position;
  Vector2 velocity;
  Vector2 acceleration;
  Color color;
  double size;
  double lifetime;
  double maxLifetime;
  ParticleType type;
  bool isActive;
  
  // Visual properties
  double opacity;
  double rotation;
  double rotationSpeed;
  
  // Physics properties
  double mass;
  double bounciness;
  double friction;
  
  Particle({
    required this.type,
    required this.position,
    Vector2? velocity,
    Vector2? acceleration,
    Color? color,
    this.size = 4.0,
    this.lifetime = 2.0,
    this.mass = 1.0,
    this.bounciness = 0.8,
    this.friction = 0.98,
  }) : velocity = velocity ?? Vector2.zero(),
       acceleration = acceleration ?? Vector2.zero(),
       color = color ?? _getDefaultColor(type),
       maxLifetime = lifetime,
       isActive = true,
       opacity = 1.0,
       rotation = 0.0,
       rotationSpeed = (Random().nextDouble() - 0.5) * 10.0;

  static Color _getDefaultColor(ParticleType type) {
    switch (type) {
      case ParticleType.fire: return Colors.orange;
      case ParticleType.water: return Colors.blue;
      case ParticleType.earth: return Colors.brown;
      case ParticleType.metal: return Colors.grey;
      case ParticleType.wood: return Colors.green;
      case ParticleType.lightning: return Colors.cyan;
      case ParticleType.smoke: return Colors.grey.withOpacity(0.5);
      case ParticleType.explosion: return Colors.red;
      case ParticleType.heal: return Colors.green;
      case ParticleType.poison: return Colors.purple;
    }
  }

  void update(double dt, Vector2 gravity) {
    if (!isActive) return;

    // Physics update
    acceleration += gravity * mass;
    velocity += acceleration * dt;
    velocity *= friction; // Air resistance
    position += velocity * dt;

    // Visual update
    lifetime -= dt;
    opacity = max(0.0, lifetime / maxLifetime);
    rotation += rotationSpeed * dt;

    // Size animation
    size *= (1.0 - 0.1 * dt); // Fade rate

    // Deactivate if dead
    if (lifetime <= 0 || size <= 0.1) {
      isActive = false;
    }
  }

  void reset() {
    position = Vector2.zero();
    velocity = Vector2.zero();
    acceleration = Vector2.zero();
    lifetime = maxLifetime;
    isActive = false;
    opacity = 1.0;
    size = 4.0;
    rotation = 0.0;
  }
}

/// Particle emitter with faction-specific behaviors
class ParticleEmitter extends Component {
  final ParticleSystemConfig config;
  final NguHanhFaction faction;
  final ParticleType particleType;
  
  final List<Particle> particles = [];
  final Random random = Random();
  
  double spawnTimer = 0.0;
  bool isEmitting = false;
  Vector2 emitPosition = Vector2.zero();
  Vector2 emitDirection = Vector2.zero();
  double emitSpread = 45.0; // degrees
  
  // Performance optimization
  final List<Particle> activeParticles = [];
  Rect cullingBounds = Rect.zero;
  
  ParticleEmitter({
    required this.config,
    required this.faction,
    required this.particleType,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _initializeParticlePool();
  }

  void _initializeParticlePool() {
    for (int i = 0; i < config.maxParticles; i++) {
      particles.add(Particle(
        type: particleType,
        position: Vector2.zero(),
      ));
    }
  }

  /// Start emitting particles
  void startEmitting({
    Vector2? position,
    Vector2? direction,
    double? spread,
  }) {
    isEmitting = true;
    if (position != null) emitPosition = position;
    if (direction != null) emitDirection = direction.normalized();
    if (spread != null) emitSpread = spread;
  }

  /// Stop emitting particles
  void stopEmitting() {
    isEmitting = false;
  }

  /// Emit burst of particles
  void emitBurst(int count, {
    Vector2? position,
    Vector2? direction,
    double? spread,
  }) {
    final pos = position ?? emitPosition;
    final dir = direction ?? emitDirection;
    final spr = spread ?? emitSpread;

    for (int i = 0; i < count; i++) {
      _emitParticle(pos, dir, spr);
    }
  }

  void _emitParticle(Vector2 position, Vector2 direction, double spread) {
    // Find inactive particle from pool
    final particle = particles.firstWhere(
      (p) => !p.isActive,
      orElse: () => particles.first,
    );

    if (particle.isActive) {
      // Pool exhausted, skip
      return;
    }

    // Calculate emission angle with spread
    final angleVariation = (random.nextDouble() - 0.5) * spread * pi / 180;
    final emitAngle = atan2(direction.y, direction.x) + angleVariation;
    
    // Calculate initial velocity
    final speed = _getEmitSpeed();
    final velocity = Vector2(
      cos(emitAngle) * speed,
      sin(emitAngle) * speed,
    );

    // Configure particle
    particle
      ..position = Vector2(position.x, position.y)
      ..velocity = velocity
      ..acceleration = Vector2.zero()
      ..color = _getParticleColor()
      ..size = _getParticleSize()
      ..lifetime = config.particleLifetime
      ..maxLifetime = config.particleLifetime
      ..isActive = true
      ..opacity = 1.0
      ..rotation = random.nextDouble() * 2 * pi;
  }

  double _getEmitSpeed() {
    switch (particleType) {
      case ParticleType.fire: return 150 + random.nextDouble() * 100;
      case ParticleType.water: return 100 + random.nextDouble() * 50;
      case ParticleType.earth: return 50 + random.nextDouble() * 30;
      case ParticleType.metal: return 200 + random.nextDouble() * 100;
      case ParticleType.wood: return 80 + random.nextDouble() * 40;
      case ParticleType.lightning: return 300 + random.nextDouble() * 200;
      case ParticleType.smoke: return 30 + random.nextDouble() * 20;
      case ParticleType.explosion: return 250 + random.nextDouble() * 150;
      case ParticleType.heal: return 60 + random.nextDouble() * 30;
      case ParticleType.poison: return 70 + random.nextDouble() * 40;
    }
  }

  Color _getParticleColor() {
    final factionData = NguHanhRegistry.get(faction);
    
    switch (particleType) {
      case ParticleType.fire:
        return faction == NguHanhFaction.hoa 
            ? factionData.primaryColor 
            : Colors.orange;
      case ParticleType.water:
        return faction == NguHanhFaction.thuy 
            ? factionData.primaryColor 
            : Colors.blue;
      case ParticleType.earth:
        return faction == NguHanhFaction.tho 
            ? factionData.primaryColor 
            : Colors.brown;
      case ParticleType.metal:
        return faction == NguHanhFaction.kim 
            ? factionData.primaryColor 
            : Colors.grey;
      case ParticleType.wood:
        return faction == NguHanhFaction.moc 
            ? factionData.primaryColor 
            : Colors.green;
      case ParticleType.lightning:
        return faction == NguHanhFaction.kim 
            ? factionData.primaryColor 
            : Colors.cyan;
      case ParticleType.smoke:
        return Colors.grey.withOpacity(0.6);
      case ParticleType.explosion:
        return factionData.primaryColor;
      case ParticleType.heal:
        return faction == NguHanhFaction.moc 
            ? factionData.primaryColor 
            : Colors.green;
      case ParticleType.poison:
        return faction == NguHanhFaction.tho 
            ? factionData.primaryColor 
            : Colors.purple;
    }
  }

  double _getParticleSize() {
    switch (particleType) {
      case ParticleType.fire: return 3 + random.nextDouble() * 4;
      case ParticleType.water: return 4 + random.nextDouble() * 3;
      case ParticleType.earth: return 5 + random.nextDouble() * 5;
      case ParticleType.metal: return 2 + random.nextDouble() * 2;
      case ParticleType.wood: return 3 + random.nextDouble() * 3;
      case ParticleType.lightning: return 1 + random.nextDouble() * 2;
      case ParticleType.smoke: return 8 + random.nextDouble() * 4;
      case ParticleType.explosion: return 6 + random.nextDouble() * 6;
      case ParticleType.heal: return 4 + random.nextDouble() * 2;
      case ParticleType.poison: return 3 + random.nextDouble() * 3;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Spawn new particles
    if (isEmitting) {
      spawnTimer += dt;
      final spawnInterval = 1.0 / config.spawnRate;
      
      while (spawnTimer >= spawnInterval) {
        _emitParticle(emitPosition, emitDirection, emitSpread);
        spawnTimer -= spawnInterval;
      }
    }

    // Update active particles
    activeParticles.clear();
    
    for (final particle in particles) {
      if (!particle.isActive) continue;
      
      particle.update(dt, config.gravity ?? Vector2.zero());
      
      // Spatial culling
      if (config.enableSpatialCulling && !_isInCullingBounds(particle)) {
        particle.isActive = false;
        continue;
      }
      
      if (particle.isActive) {
        activeParticles.add(particle);
      }
    }
  }

  bool _isInCullingBounds(Particle particle) {
    return cullingBounds.contains(particle.position.toOffset());
  }

  @override
  void render(Canvas canvas) {
    for (final particle in activeParticles) {
      _renderParticle(canvas, particle);
    }
  }

  void _renderParticle(Canvas canvas, Particle particle) {
    final paint = Paint()
      ..color = particle.color.withOpacity(particle.opacity)
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(particle.position.x, particle.position.y);
    canvas.rotate(particle.rotation);
    
    // Render based on particle type
    switch (particle.type) {
      case ParticleType.lightning:
        _renderLightning(canvas, particle, paint);
        break;
      case ParticleType.explosion:
        _renderExplosion(canvas, particle, paint);
        break;
      default:
        _renderDefault(canvas, particle, paint);
    }
    
    canvas.restore();
  }

  void _renderDefault(Canvas canvas, Particle particle, Paint paint) {
    canvas.drawCircle(
      Offset.zero,
      particle.size,
      paint,
    );
  }

  void _renderLightning(Canvas canvas, Particle particle, Paint paint) {
    final path = Path();
    path.moveTo(-particle.size, 0);
    path.lineTo(particle.size, 0);
    
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    canvas.drawPath(path, paint);
  }

  void _renderExplosion(Canvas canvas, Particle particle, Paint paint) {
    // Render as expanding ring
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 2;
    
    canvas.drawCircle(
      Offset.zero,
      particle.size * 2,
      paint,
    );
  }

  /// Update culling bounds for optimization
  void updateCullingBounds(Rect bounds) {
    cullingBounds = Rect.fromLTRB(
      bounds.left - 50, 
      bounds.top - 50,
      bounds.right + 50, 
      bounds.bottom + 50,
    );
  }

  /// Get performance metrics
  Map<String, dynamic> getMetrics() {
    return {
      'activeParticles': activeParticles.length,
      'totalParticles': particles.length,
      'poolUtilization': activeParticles.length / particles.length,
      'isEmitting': isEmitting,
    };
  }
}

/// Faction-specific particle effects manager
class FactionParticleManager extends Component {
  final Map<ParticleType, ParticleEmitter> emitters = {};
  final NguHanhFaction faction;
  
  FactionParticleManager({required this.faction});

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _initializeEmitters();
  }

  void _initializeEmitters() {
    final config = ParticleSystemConfig(
      maxParticles: 500,
      spawnRate: 120,
      particleLifetime: 3.0,
      enableSpatialCulling: true,
    );

    // Create emitters for each particle type
    for (final type in ParticleType.values) {
      final emitter = ParticleEmitter(
        config: config,
        faction: faction,
        particleType: type,
      );
      emitters[type] = emitter;
      add(emitter);
    }
  }

  /// Play faction-specific ability effect
  void playAbilityEffect(Vector2 position) {
    switch (faction) {
      case NguHanhFaction.kim:
        emitters[ParticleType.metal]?.emitBurst(30, position: position);
        emitters[ParticleType.lightning]?.emitBurst(20, position: position);
        break;
      case NguHanhFaction.moc:
        emitters[ParticleType.wood]?.emitBurst(25, position: position);
        emitters[ParticleType.heal]?.emitBurst(15, position: position);
        break;
      case NguHanhFaction.hoa:
        emitters[ParticleType.fire]?.emitBurst(40, position: position);
        emitters[ParticleType.explosion]?.emitBurst(10, position: position);
        break;
      case NguHanhFaction.thuy:
        emitters[ParticleType.water]?.emitBurst(35, position: position);
        emitters[ParticleType.poison]?.emitBurst(20, position: position);
        break;
      case NguHanhFaction.tho:
        emitters[ParticleType.earth]?.emitBurst(30, position: position);
        emitters[ParticleType.smoke]?.emitBurst(25, position: position);
        break;
    }
  }

  /// Play evolution effect
  void playEvolutionEffect(Vector2 position) {
    emitters[ParticleType.explosion]?.emitBurst(50, position: position);
    emitters[ParticleType.lightning]?.emitBurst(30, position: position);
  }

  /// Play damage effect
  void playDamageEffect(Vector2 position, bool isCritical) {
    final particleType = faction == NguHanhFaction.kim ? ParticleType.lightning : ParticleType.explosion;
    final count = isCritical ? 20 : 10;
    emitters[particleType]?.emitBurst(count, position: position);
  }

  /// Play healing effect
  void playHealEffect(Vector2 position) {
    emitters[ParticleType.heal]?.emitBurst(25, position: position);
    emitters[ParticleType.water]?.emitBurst(15, position: position);
  }
}
