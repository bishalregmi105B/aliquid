import 'dart:ui' as ui;

/// Loads and caches the compiled Flutter fragment programs for Liquid Glass.
///
/// Calling [ensureLoaded] in `main()` before `runApp()` guarantees that the
/// first Liquid Glass frame renders with shaders immediately without a fallback
/// frame.
class GlassShaders {
  GlassShaders._();

  static const _lensAsset = 'packages/aliquid/shaders/liquid_glass_lens.frag';
  static const _gatherAsset = 'packages/aliquid/shaders/liquid_glass_gather.frag';
  static const _waveAsset = 'packages/aliquid/shaders/liquid_glass_wave.frag';

  static ui.FragmentProgram? _lensProgram;
  static ui.FragmentProgram? _gatherProgram;
  static ui.FragmentProgram? _waveProgram;
  static Future<void>? _loading;
  static bool _failed = false;

  /// Whether the current rendering backend supports `ImageFilter.shader`
  /// (true on Impeller Android/iOS/Desktop, false on legacy Skia / Web HTML).
  static bool get isShaderFilterSupported => ui.ImageFilter.isShaderFilterSupported;

  static ui.FragmentProgram? get lensProgram => _lensProgram;
  static ui.FragmentProgram? get gatherProgram => _gatherProgram;
  static ui.FragmentProgram? get waveProgram => _waveProgram;

  static bool get isLoaded => _lensProgram != null;
  static bool get hasFailed => _failed;

  /// Preloads all Liquid Glass shaders once.
  static Future<void> ensureLoaded() {
    if (_lensProgram != null || _failed) return Future.value();
    return _loading ??= _loadAll();
  }

  static Future<void> _loadAll() async {
    try {
      _lensProgram = await _loadWithFallback(
        _lensAsset,
        'shaders/liquid_glass_lens.frag',
      );
      _gatherProgram = await _loadWithFallback(
        _gatherAsset,
        'shaders/liquid_glass_gather.frag',
      );
      _waveProgram = await _loadWithFallback(
        _waveAsset,
        'shaders/liquid_glass_wave.frag',
      );
    } catch (_) {
      _failed = true;
    }
  }

  static Future<ui.FragmentProgram> _loadWithFallback(
    String packagePath,
    String localPath,
  ) async {
    try {
      return await ui.FragmentProgram.fromAsset(packagePath);
    } catch (_) {
      return ui.FragmentProgram.fromAsset(localPath);
    }
  }
}
