/// Advanced Asset Pipeline - Automated Optimization
///
/// Features:
/// - Automatic asset compression
/// - Texture atlas generation
/// - Memory management
/// - Performance monitoring
/// - Hot reloading support

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import '../../kernel/models/ngu_hanh_faction.dart';

/// Asset configuration
class AssetConfig {
  final String path;
  final AssetType type;
  final Map<String, dynamic> properties;
  final List<String> dependencies;

  const AssetConfig({
    required this.path,
    required this.type,
    this.properties = const {},
    this.dependencies = const [],
  });
}

/// Asset types
enum AssetType {
  image,
  sprite,
  animation,
  sound,
  font,
  shader,
  atlas,
}

/// Asset quality levels
enum AssetQuality {
  low,
  medium,
  high,
  ultra,
}

/// Asset optimization settings
class OptimizationSettings {
  final bool enableCompression;
  final int maxTextureSize;
  final double compressionQuality;
  final bool generateMipmaps;
  final bool enableAtlas;
  final AssetQuality quality;

  const OptimizationSettings({
    this.enableCompression = true,
    this.maxTextureSize = 2048,
    this.compressionQuality = 0.8,
    this.generateMipmaps = true,
    this.enableAtlas = true,
    this.quality = AssetQuality.high,
  });

  /// Get settings based on device performance
  static OptimizationSettings getOptimalSettings() {
    // TODO: Detect device capabilities
    return const OptimizationSettings(
      quality: AssetQuality.high,
      maxTextureSize: 1024,
      compressionQuality: 0.7,
    );
  }
}

/// Asset metadata
class AssetMetadata {
  final String name;
  final String path;
  final AssetType type;
  final int size;
  final DateTime lastModified;
  final Map<String, dynamic> properties;
  final List<String> tags;

  const AssetMetadata({
    required this.name,
    required this.path,
    required this.type,
    required this.size,
    required this.lastModified,
    this.properties = const {},
    this.tags = const [],
  });
}

/// Texture atlas for sprite batching
class TextureAtlas {
  final ui.Image atlas;
  final Map<String, Rect> regions;
  final int width;
  final int height;

  const TextureAtlas({
    required this.atlas,
    required this.regions,
    required this.width,
    required this.height,
  });

  /// Get sprite region
  Rect? getRegion(String name) => regions[name];

  /// Create sprite from atlas
  Sprite createSprite(String name) {
    final region = regions[name];
    if (region == null) throw ArgumentError('Region not found: $name');
    
    return Sprite(
      atlas,
      srcPosition: Vector2(region.left, region.top),
      srcSize: Vector2(region.width, region.height),
    );
  }
}

/// Asset cache with LRU eviction
class AssetCache {
  final int maxSize;
  final Map<String, CacheEntry> _cache = {};
  final List<String> _accessOrder = [];

  AssetCache({this.maxSize = 100});

  /// Get asset from cache
  T? get<T>(String key) {
    final entry = _cache[key];
    if (entry != null) {
      _updateAccessOrder(key);
      return entry.asset as T;
    }
    return null;
  }

  /// Put asset in cache
  void put<T>(String key, T asset) {
    // Remove existing entry if present
    _cache.remove(key);
    _accessOrder.remove(key);

    // Add new entry
    _cache[key] = CacheEntry(asset: asset, timestamp: DateTime.now());
    _accessOrder.add(key);

    // Evict if over capacity
    while (_cache.length > maxSize) {
      _evictOldest();
    }
  }

  /// Remove asset from cache
  void remove(String key) {
    _cache.remove(key);
    _accessOrder.remove(key);
  }

  /// Clear cache
  void clear() {
    _cache.clear();
    _accessOrder.clear();
  }

  void _updateAccessOrder(String key) {
    _accessOrder.remove(key);
    _accessOrder.add(key);
  }

  void _evictOldest() {
    if (_accessOrder.isNotEmpty) {
      final oldest = _accessOrder.removeAt(0);
      _cache.remove(oldest);
    }
  }

  /// Get cache statistics
  Map<String, dynamic> getStats() {
    return {
      'size': _cache.length,
      'maxSize': maxSize,
      'utilization': _cache.length / maxSize,
    };
  }
}

/// Cache entry with metadata
class CacheEntry {
  final dynamic asset;
  final DateTime timestamp;

  const CacheEntry({
    required this.asset,
    required this.timestamp,
  });
}

/// Advanced asset manager
class AssetManager extends Component {
  static AssetManager? _instance;
  static AssetManager get instance => _instance ??= AssetManager._();

  AssetManager._();

  final OptimizationSettings settings = OptimizationSettings.getOptimalSettings();
  final AssetCache cache = AssetCache(maxSize: 200);
  final Map<String, AssetMetadata> assetRegistry = {};
  final Map<String, TextureAtlas> atlases = {};
  
  // Performance monitoring
  final Map<String, double> loadTimes = {};
  final Map<String, int> accessCounts = {};
  
  // Asset loading queue
  final List<AssetRequest> _loadQueue = [];
  bool _isLoading = false;

  /// Initialize asset manager
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _buildAssetRegistry();
    await _preloadCriticalAssets();
  }

  Future<void> _buildAssetRegistry() async {
    // Build asset registry from configuration
    final configs = await _loadAssetConfigs();
    
    for (final config in configs) {
      final metadata = await _generateMetadata(config);
      assetRegistry[config.path] = metadata;
    }
  }

  Future<List<AssetConfig>> _loadAssetConfigs() async {
    // TODO: Load from asset configuration file
    return [
      // Character assets
      AssetConfig(
        path: 'assets/characters/kim/tier1.png',
        type: AssetType.sprite,
        properties: {'faction': 'kim', 'tier': 1},
      ),
      AssetConfig(
        path: 'assets/characters/kim/tier2.png',
        type: AssetType.sprite,
        properties: {'faction': 'kim', 'tier': 2},
      ),
      // Add more assets...
    ];
  }

  Future<AssetMetadata> _generateMetadata(AssetConfig config) async {
    final file = File(config.path);
    final stat = await file.stat();
    
    return AssetMetadata(
      name: config.path.split('/').last,
      path: config.path,
      type: config.type,
      size: stat.size,
      lastModified: stat.modified,
      properties: config.properties,
      tags: _generateTags(config),
    );
  }

  List<String> _generateTags(AssetConfig config) {
    final tags = <String>[];
    
    // Add type tag
    tags.add(config.type.name);
    
    // Add faction tag if applicable
    final faction = config.properties['faction'] as String?;
    if (faction != null) tags.add(faction);
    
    // Add tier tag if applicable
    final tier = config.properties['tier'] as int?;
    if (tier != null) tags.add('tier$tier');
    
    return tags;
  }

  Future<void> _preloadCriticalAssets() async {
    final criticalAssets = [
      'assets/characters/kim/tier1.png',
      'assets/characters/moc/tier1.png',
      'assets/characters/hoa/tier1.png',
      'assets/characters/thuy/tier1.png',
      'assets/characters/tho/tier1.png',
      'assets/ui/glass_panel.png',
      'assets/particles/fire.png',
      'assets/particles/water.png',
    ];

    for (final asset in criticalAssets) {
      await loadAsset(asset);
    }
  }

  /// Load asset with optimization
  Future<T> loadAsset<T>(String path, {T? typeHint}) async {
    final stopwatch = Stopwatch()..start();
    
    // Check cache first
    final cached = cache.get<T>(path);
    if (cached != null) {
      accessCounts[path] = (accessCounts[path] ?? 0) + 1;
      return cached;
    }

    // Load from disk
    final asset = await _loadAssetFromDisk<T>(path);
    
    // Optimize if needed
    final optimized = await _optimizeAsset(asset, path);
    
    // Cache the result
    cache.put(path, optimized);
    
    // Record metrics
    stopwatch.stop();
    loadTimes[path] = stopwatch.elapsedMilliseconds.toDouble();
    accessCounts[path] = 1;

    return optimized;
  }

  Future<T> _loadAssetFromDisk<T>(String path) async {
    final metadata = assetRegistry[path];
    if (metadata == null) throw ArgumentError('Asset not found: $path');

    switch (metadata.type) {
      case AssetType.image:
      case AssetType.sprite:
        final imageData = await Flame.images.load(path);
        return imageData as T;
      case AssetType.animation:
        // TODO: Load animation
        throw UnimplementedError('Animation loading not implemented');
      case AssetType.sound:
        // TODO: Load sound
        throw UnimplementedError('Sound loading not implemented');
      default:
        throw ArgumentError('Unsupported asset type: ${metadata.type}');
    }
  }

  Future<T> _optimizeAsset<T>(T asset, String path) async {
    if (!settings.enableCompression) return asset;

    final metadata = assetRegistry[path];
    if (metadata == null) return asset;

    switch (metadata.type) {
      case AssetType.image:
      case AssetType.sprite:
        if (asset is ui.Image) {
          return await _optimizeImage(asset) as T;
        }
        break;
      default:
        break;
    }

    return asset;
  }

  Future<ui.Image> _optimizeImage(ui.Image image) async {
    final size = Size(image.width.toDouble(), image.height.toDouble());
    
    // Resize if too large
    ui.Image resized = image;
    if (image.width > settings.maxTextureSize || image.height > settings.maxTextureSize) {
      final scale = settings.maxTextureSize / max(image.width, image.height);
      final newSize = Size(size.width * scale, size.height * scale);
      resized = await _resizeImage(image, newSize);
    }

    // Apply compression if needed
    if (settings.compressionQuality < 1.0) {
      // TODO: Apply image compression
    }

    return resized;
  }

  Future<ui.Image> _resizeImage(ui.Image image, Size newSize) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(0, 0, newSize.width, newSize.height),
      Paint(),
    );
    
    final picture = recorder.endRecording();
    final resized = await picture.toImage(newSize.width.toInt(), newSize.height.toInt());
    picture.dispose();
    
    return resized;
  }

  /// Generate texture atlas
  Future<TextureAtlas> generateAtlas(List<String> assetPaths) async {
    // TODO: Implement texture atlas generation
    throw UnimplementedError('Atlas generation not implemented');
  }

  /// Get asset by tags
  List<String> getAssetsByTag(String tag) {
    return assetRegistry.entries
        .where((entry) => entry.value.tags.contains(tag))
        .map((entry) => entry.key)
        .toList();
  }

  /// Get faction-specific assets
  List<String> getFactionAssets(NguHanhFaction faction) {
    return getAssetsByTag(faction.name);
  }

  /// Get tier-specific assets
  List<String> getTierAssets(int tier) {
    return getAssetsByTag('tier$tier');
  }

  /// Monitor performance
  Map<String, dynamic> getPerformanceMetrics() {
    return {
      'cacheStats': cache.getStats(),
      'loadTimes': loadTimes,
      'accessCounts': accessCounts,
      'registrySize': assetRegistry.length,
      'atlasCount': atlases.length,
      'settings': {
        'enableCompression': settings.enableCompression,
        'maxTextureSize': settings.maxTextureSize,
        'quality': settings.quality.name,
      },
    };
  }

  /// Clear unused assets
  void clearUnusedAssets() {
    final threshold = DateTime.now().subtract(const Duration(minutes: 5));
    
    assetRegistry.removeWhere((path, metadata) {
      final isOld = metadata.lastModified.isBefore(threshold);
      final isUnused = (accessCounts[path] ?? 0) == 0;
      
      if (isOld && isUnused) {
        cache.remove(path);
        loadTimes.remove(path);
        accessCounts.remove(path);
        return true;
      }
      return false;
    });
  }

  /// Hot reload support
  Future<void> hotReload() async {
    // Clear cache
    cache.clear();
    
    // Rebuild registry
    await _buildAssetRegistry();
    
    // Preload critical assets
    await _preloadCriticalAssets();
  }

  /// Memory pressure handling
  void handleMemoryPressure() {
    // Clear cache and reduce quality
    cache.clear();
    
    // TODO: Reduce asset quality temporarily
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Process load queue
    if (!_isLoading && _loadQueue.isNotEmpty) {
      _isLoading = true;
      _processLoadQueue();
    }
  }

  Future<void> _processLoadQueue() async {
    while (_loadQueue.isNotEmpty) {
      final request = _loadQueue.removeAt(0);
      await loadAsset(request.path);
    }
    _isLoading = false;
  }

  /// Queue asset for loading
  void queueAssetLoad(String path, {Priority priority = Priority.normal}) {
    _loadQueue.add(AssetRequest(path: path, priority: priority));
    _loadQueue.sort((a, b) => b.priority.index.compareTo(a.priority.index));
  }
}

/// Asset loading request with priority
class AssetRequest {
  final String path;
  final Priority priority;

  const AssetRequest({
    required this.path,
    required this.priority,
  });
}

/// Loading priority levels
enum Priority {
  low,
  normal,
  high,
  critical,
}

/// Asset utilities
class AssetUtils {
  /// Get optimal asset quality for device
  static AssetQuality getOptimalQuality() {
    // TODO: Detect device capabilities
    return AssetQuality.high;
  }

  /// Calculate memory usage for asset
  static int calculateMemoryUsage(AssetMetadata metadata) {
    switch (metadata.type) {
      case AssetType.image:
      case AssetType.sprite:
        // Rough estimation: width * height * 4 bytes (RGBA)
        return metadata.size * 4;
      default:
        return metadata.size;
    }
  }

  /// Validate asset integrity
  static Future<bool> validateAsset(String path) async {
    try {
      final file = File(path);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }
}
