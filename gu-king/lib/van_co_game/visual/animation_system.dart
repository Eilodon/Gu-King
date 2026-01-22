/// Advanced Animation System - State Machine Architecture
///
/// Features:
/// - Hierarchical state machine
/// - Animation blending
/// - Faction-specific animations
/// - Performance optimization
/// - Event-driven transitions

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import '../../kernel/models/ngu_hanh_faction.dart';
import '../../kernel/systems/size_manager.dart';

/// Animation states for characters
enum AnimationState {
  idle,
  moving,
  attacking,
  hurt,
  dying,
  evolving,
  special,
  split,
  eject,
}

/// Animation parameters
class AnimationParams {
  final double duration;
  final bool loop;
  final Curve curve;
  final Map<String, dynamic> data;

  const AnimationParams({
    this.duration = 1.0,
    this.loop = false,
    this.curve = Curves.linear,
    this.data = const {},
  });
}

/// Animation clip with frames
class AnimationClip {
  final String name;
  final List<String> frames;
  final AnimationParams params;
  final List<AnimationEvent> events;

  const AnimationClip({
    required this.name,
    required this.frames,
    required this.params,
    this.events = const [],
  });
}

/// Animation event for callbacks
class AnimationEvent {
  final double time;
  final String type;
  final Map<String, dynamic> data;

  const AnimationEvent({
    required this.time,
    required this.type,
    this.data = const {},
  });
}

/// State machine node
class StateNode {
  final AnimationState state;
  final AnimationClip animation;
  final Map<AnimationState, StateTransition> transitions;
  final List<StateCondition> conditions;

  const StateNode({
    required this.state,
    required this.animation,
    required this.transitions,
    this.conditions = const [],
  });
}

/// State transition rule
class StateTransition {
  final AnimationState targetState;
  final double priority;
  final bool interruptible;
  final String? trigger;

  const StateTransition({
    required this.targetState,
    this.priority = 1.0,
    this.interruptible = true,
    this.trigger,
  });
}

/// Condition for state transitions
class StateCondition {
  final String type;
  final Map<String, dynamic> parameters;
  final bool required;

  const StateCondition({
    required this.type,
    required this.parameters,
    this.required = true,
  });
}

/// Advanced animation state machine
class AnimationStateMachine extends Component {
  final NguHanhFaction faction;
  final Map<AnimationState, StateNode> states = {};
  AnimationState currentState = AnimationState.idle;
  AnimationState? previousState;
  
  // Animation control
  double animationTime = 0.0;
  double transitionTime = 0.0;
  bool isTransitioning = false;
  AnimationState? targetState;
  
  // Animation blending
  final Map<AnimationState, double> blendWeights = {};
  double blendDuration = 0.3;
  
  // Events
  final Map<String, List<Function(Map<String, dynamic>)>> eventListeners = {};

  AnimationStateMachine({required this.faction});

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _buildStateMachine();
  }

  void _buildStateMachine() {
    // Build faction-specific state machine
    switch (faction) {
      case NguHanhFaction.kim:
        _buildKimStateMachine();
        break;
      case NguHanhFaction.moc:
        _buildMocStateMachine();
        break;
      case NguHanhFaction.hoa:
        _buildHoaStateMachine();
        break;
      case NguHanhFaction.thuy:
        _buildThuyStateMachine();
        break;
      case NguHanhFaction.tho:
        _buildThoStateMachine();
        break;
    }
  }

  void _buildKimStateMachine() {
    // Kim Tộc - Fast, precise movements
    states[AnimationState.idle] = StateNode(
      state: AnimationState.idle,
      animation: AnimationClip(
        name: 'kim_idle',
        frames: ['idle_1', 'idle_2', 'idle_3'],
        params: AnimationParams(duration: 2.0, loop: true),
      ),
      transitions: {
        AnimationState.moving: StateTransition(targetState: AnimationState.moving, priority: 2.0),
        AnimationState.attacking: StateTransition(targetState: AnimationState.attacking, priority: 3.0),
        AnimationState.hurt: StateTransition(targetState: AnimationState.hurt, priority: 4.0),
      },
    );

    states[AnimationState.moving] = StateNode(
      state: AnimationState.moving,
      animation: AnimationClip(
        name: 'kim_move',
        frames: ['move_1', 'move_2', 'move_3', 'move_4'],
        params: AnimationParams(duration: 0.8, loop: true),
        events: [
          AnimationEvent(time: 0.2, type: 'footstep'),
          AnimationEvent(time: 0.6, type: 'footstep'),
        ],
      ),
      transitions: {
        AnimationState.idle: StateTransition(targetState: AnimationState.idle, priority: 1.0),
        AnimationState.attacking: StateTransition(targetState: AnimationState.attacking, priority: 3.0),
        AnimationState.split: StateTransition(targetState: AnimationState.split, priority: 2.5),
      },
    );

    states[AnimationState.attacking] = StateNode(
      state: AnimationState.attacking,
      animation: AnimationClip(
        name: 'kim_attack',
        frames: ['attack_1', 'attack_2', 'attack_3', 'attack_4'],
        params: AnimationParams(duration: 1.2),
        events: [
          AnimationEvent(time: 0.6, type: 'attack_hit'),
          AnimationEvent(time: 1.0, type: 'attack_finish'),
        ],
      ),
      transitions: {
        AnimationState.idle: StateTransition(targetState: AnimationState.idle, priority: 1.0),
      },
    );

    // Add more states...
  }

  void _buildMocStateMachine() {
    // Mộc Tộc - Smooth, flowing movements
    states[AnimationState.idle] = StateNode(
      state: AnimationState.idle,
      animation: AnimationClip(
        name: 'moc_idle',
        frames: ['idle_1', 'idle_2', 'idle_3', 'idle_4'],
        params: AnimationParams(duration: 3.0, loop: true),
      ),
      transitions: {
        AnimationState.moving: StateTransition(targetState: AnimationState.moving, priority: 2.0),
        AnimationState.attacking: StateTransition(targetState: AnimationState.attacking, priority: 3.0),
      },
    );

    states[AnimationState.moving] = StateNode(
      state: AnimationState.moving,
      animation: AnimationClip(
        name: 'moc_move',
        frames: ['move_1', 'move_2', 'move_3', 'move_4', 'move_5', 'move_6'],
        params: AnimationParams(duration: 1.5, loop: true),
        events: [
          AnimationEvent(time: 0.3, type: 'slither'),
          AnimationEvent(time: 0.9, type: 'slither'),
        ],
      ),
      transitions: {
        AnimationState.idle: StateTransition(targetState: AnimationState.idle, priority: 1.0),
        AnimationState.attacking: StateTransition(targetState: AnimationState.attacking, priority: 3.0),
      },
    );

    // Add more states...
  }

  void _buildHoaStateMachine() {
    // Hỏa Tộc - Explosive, powerful movements
    states[AnimationState.idle] = StateNode(
      state: AnimationState.idle,
      animation: AnimationClip(
        name: 'hoa_idle',
        frames: ['idle_1', 'idle_2'],
        params: AnimationParams(duration: 2.5, loop: true),
      ),
      transitions: {
        AnimationState.moving: StateTransition(targetState: AnimationState.moving, priority: 2.0),
        AnimationState.attacking: StateTransition(targetState: AnimationState.attacking, priority: 3.0),
      },
    );

    // Add more states...
  }

  void _buildThuyStateMachine() {
    // Thủy Tộc - Graceful, fluid movements
    states[AnimationState.idle] = StateNode(
      state: AnimationState.idle,
      animation: AnimationClip(
        name: 'thuy_idle',
        frames: ['idle_1', 'idle_2', 'idle_3', 'idle_4', 'idle_5'],
        params: AnimationParams(duration: 4.0, loop: true),
      ),
      transitions: {
        AnimationState.moving: StateTransition(targetState: AnimationState.moving, priority: 2.0),
        AnimationState.attacking: StateTransition(targetState: AnimationState.attacking, priority: 3.0),
      },
    );

    // Add more states...
  }

  void _buildThoStateMachine() {
    // Thổ Tộc - Heavy, deliberate movements
    states[AnimationState.idle] = StateNode(
      state: AnimationState.idle,
      animation: AnimationClip(
        name: 'tho_idle',
        frames: ['idle_1', 'idle_2'],
        params: AnimationParams(duration: 3.5, loop: true),
      ),
      transitions: {
        AnimationState.moving: StateTransition(targetState: AnimationState.moving, priority: 2.0),
        AnimationState.attacking: StateTransition(targetState: AnimationState.attacking, priority: 3.0),
      },
    );

    // Add more states...
  }

  /// Trigger state transition
  void triggerTransition(AnimationState newState, {String? trigger}) {
    final currentNode = states[currentState];
    if (currentNode == null) return;

    // Check if transition is allowed
    final transition = currentNode.transitions[newState];
    if (transition == null) return;

    // Check interruptibility
    if (!transition.interruptible && isTransitioning) return;

    // Start transition
    _startTransition(newState, transition);
  }

  void _startTransition(AnimationState newState, StateTransition transition) {
    previousState = currentState;
    targetState = newState;
    isTransitioning = true;
    transitionTime = 0.0;

    // Initialize blend weights
    blendWeights.clear();
    blendWeights[currentState] = 1.0;
    blendWeights[newState] = 0.0;

    // Trigger transition start event
    _triggerEvent('transition_start', {
      'from': currentState,
      'to': newState,
      'trigger': transition.trigger,
    });
  }

  /// Update animation state machine
  @override
  void update(double dt) {
    super.update(dt);

    // Update animation time
    animationTime += dt;

    // Handle transitions
    if (isTransitioning && targetState != null) {
      _updateTransition(dt);
    }

    // Update current animation
    _updateCurrentAnimation(dt);

    // Check conditions
    _checkConditions();
  }

  void _updateTransition(double dt) {
    transitionTime += dt;

    // Update blend weights
    final blendProgress = (transitionTime / blendDuration).clamp(0.0, 1.0);
    blendWeights[previousState!] = 1.0 - blendProgress;
    blendWeights[targetState!] = blendProgress;

    // Complete transition
    if (transitionTime >= blendDuration) {
      currentState = targetState!;
      isTransitioning = false;
      targetState = null;
      animationTime = 0.0;
      blendWeights.clear();
      blendWeights[currentState] = 1.0;

      // Trigger transition complete event
      _triggerEvent('transition_complete', {
        'state': currentState,
      });
    }
  }

  void _updateCurrentAnimation(double dt) {
    final currentNode = states[currentState];
    if (currentNode == null) return;

    final animation = currentNode.animation;
    final duration = animation.params.duration;

    // Handle looping
    if (animationTime >= duration) {
      if (animation.params.loop) {
        animationTime = animationTime % duration;
      } else {
        animationTime = duration;
        // Trigger animation complete event
        _triggerEvent('animation_complete', {
          'animation': animation.name,
        });
      }
    }

    // Trigger animation events
    for (final event in animation.events) {
      if ((animationTime - dt < event.time && animationTime >= event.time) ||
          (animation.params.loop && (animationTime % duration) >= event.time && 
           (animationTime - dt) % duration < event.time)) {
        _triggerEvent(event.type, event.data);
      }
    }
  }

  void _checkConditions() {
    final currentNode = states[currentState];
    if (currentNode == null) return;

    for (final condition in currentNode.conditions) {
      if (_evaluateCondition(condition)) {
        // Find matching transition
        for (final transition in currentNode.transitions.values) {
          if (transition.trigger == condition.type) {
            triggerTransition(transition.targetState, trigger: transition.trigger);
            break;
          }
        }
      }
    }
  }

  bool _evaluateCondition(StateCondition condition) {
    switch (condition.type) {
      case 'health_low':
        // TODO: Check health condition
        return false;
      case 'size_threshold':
        final threshold = condition.parameters['threshold'] as double?;
        // TODO: Check size condition
        return false;
      case 'enemy_nearby':
        final range = condition.parameters['range'] as double?;
        // TODO: Check enemy proximity
        return false;
      default:
        return false;
    }
  }

  void _triggerEvent(String type, Map<String, dynamic> data) {
    final listeners = eventListeners[type];
    if (listeners != null) {
      for (final listener in listeners) {
        listener(data);
      }
    }
  }

  /// Add event listener
  void addEventListener(String type, Function(Map<String, dynamic>) listener) {
    eventListeners.putIfAbsent(type, () => []).add(listener);
  }

  /// Remove event listener
  void removeEventListener(String type, Function(Map<String, dynamic>) listener) {
    eventListeners[type]?.remove(listener);
  }

  /// Get current animation frame
  String getCurrentFrame() {
    final currentNode = states[currentState];
    if (currentNode == null) return '';

    final animation = currentNode.animation;
    final frameIndex = (animationTime / animation.params.duration * animation.frames.length).floor();
    return animation.frames[frameIndex % animation.frames.length];
  }

  /// Get animation blend data
  Map<String, double> getBlendData() {
    return Map.from(blendWeights);
  }

  /// Force state (for debugging)
  void forceState(AnimationState state) {
    currentState = state;
    animationTime = 0.0;
    isTransitioning = false;
    targetState = null;
    blendWeights.clear();
    blendWeights[currentState] = 1.0;
  }

  /// Get state machine info
  Map<String, dynamic> getInfo() {
    return {
      'currentState': currentState,
      'previousState': previousState,
      'isTransitioning': isTransitioning,
      'targetState': targetState,
      'animationTime': animationTime,
      'transitionTime': transitionTime,
      'blendWeights': blendWeights,
    };
  }
}

/// Animation renderer component
class AnimationRenderer extends Component {
  final AnimationStateMachine stateMachine;
  final Map<String, Sprite> spriteCache = {};
  
  late NguHanhFaction faction;
  double animationSpeed = 1.0;

  AnimationRenderer({required this.stateMachine});

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _loadSprites();
    _setupEventListeners();
  }

  Future<void> _loadSprites() async {
    // Load faction-specific sprites
    // TODO: Implement sprite loading
  }

  void _setupEventListeners() {
    stateMachine.addEventListener('footstep', (data) {
      // Play footstep sound
      // Create footstep particle effect
    });

    stateMachine.addEventListener('attack_hit', (data) {
      // Play attack sound
      // Create attack effect
    });

    stateMachine.addEventListener('transition_start', (data) {
      // Handle transition effects
    });
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    final blendData = stateMachine.getBlendData();
    
    // Render blended animations
    for (final entry in blendData.entries) {
      final stateStr = entry.key;
      final weight = entry.value;
      if (weight > 0.01) { // Skip negligible weights
        // stateStr is a String from toString(), need to parse AnimationState
        // For now, just render current state
        _renderCurrentState(canvas, weight);
      }
    }
  }

  void _renderCurrentState(Canvas canvas, double weight) {
    final frame = stateMachine.getCurrentFrame();
    final sprite = spriteCache[frame];
    
    if (sprite != null) {
      canvas.save();
      // Apply opacity via color filter instead of globalAlpha
      sprite.render(canvas);
      canvas.restore();
    }
  }

  void _renderAnimationState(Canvas canvas, AnimationState state, double weight) {
    final frame = stateMachine.getCurrentFrame();
    final sprite = spriteCache[frame];
    
    if (sprite != null) {
      canvas.save();
      // Canvas doesn't have globalAlpha, skip opacity for now
      sprite.render(canvas);
      canvas.restore();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    stateMachine.update(dt * animationSpeed);
  }
}
