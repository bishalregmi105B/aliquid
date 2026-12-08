import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../engine/glass_optics.dart';
import '../engine/spring.dart';
import 'glass_layer.dart';

/// A single result entry inside a [GlassSearchLayer].
@immutable
class GlassSearchItem {
  const GlassSearchItem({
    required this.value,
    required this.label,
    this.description,
    this.icon,
    this.keywords = const [],
    this.disabled = false,
  });

  final String value;
  final String label;
  final String? description;
  final Widget? icon;
  final List<String> keywords;
  final bool disabled;
}

/// A search source layer in [GlassSearch] (e.g., Apps, Files, People).
@immutable
class GlassSearchLayer {
  const GlassSearchLayer({
    required this.value,
    required this.label,
    required this.icon,
    this.items = const [],
    this.search,
  });

  final String value;
  final String label;
  final Widget icon;
  final List<GlassSearchItem> items;
  final Future<List<GlassSearchItem>> Function(String query)? search;
}

/// 15. **Find** — Multi-layer liquid glass search field whose layers bud off
/// as up to 4 trailing droplets when idle under focus, melt back in when
/// typing, and expand smoothly into ranked results.
class GlassSearch extends StatefulWidget {
  const GlassSearch({
    required this.layers,
    this.placeholder = 'Search',
    this.onAction,
    this.onQueryChange,
    this.layersAfter = const Duration(milliseconds: 2000),
    this.emptyMessage = 'No results',
    this.limit = 50,
    this.material = GlassMaterial.clear,
    this.tint = 0.74,
    this.blur = 3.5,
    this.tempo,
    this.width = 360,
    super.key,
  });

  final List<GlassSearchLayer> layers;
  final String placeholder;
  final FutureOr<void> Function(GlassSearchItem item, GlassSearchLayer layer)?
      onAction;
  final ValueChanged<String>? onQueryChange;
  final Duration layersAfter;
  final String emptyMessage;
  final int limit;
  final GlassMaterial material;
  final double tint;
  final double blur;
  final GlassTempo? tempo;
  final double width;

  @override
  State<GlassSearch> createState() => _GlassSearchState();
}

class _GlassSearchState extends State<GlassSearch>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  final _textController = TextEditingController();
  final _focusNode = FocusNode();

  String _query = '';
  String? _selectedLayer;
  bool _budded = false;
  Timer? _budTimer;
  final Map<String, List<GlassSearchItem>> _remote = {};
  int _searchGen = 0;

  // Chain droplet spring (0 = melted in, 1 = budded out)
  final _bud = GlassSpring(0.0, 0.0);

  static const _height = 48.0;
  static const _gap = 8.0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _budTimer?.cancel();
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _textController.dispose();
    _ticker.dispose();
    super.dispose();
  }

  void _wake() {
    if (!mounted) return;
    if (!_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    }
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus && _query.isEmpty && _selectedLayer == null) {
      _budTimer?.cancel();
      _budTimer = Timer(widget.layersAfter, () {
        if (!mounted || _query.isNotEmpty || _selectedLayer != null) return;
        setState(() => _budded = true);
        _wake();
      });
    } else {
      _budTimer?.cancel();
      if (_budded) {
        setState(() => _budded = false);
        _wake();
      }
    }
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == Duration.zero
        ? 1.0 / 60.0
        : ((elapsed - _lastTick).inMicroseconds / 1e6).clamp(0.001, 0.033);
    _lastTick = elapsed;

    final target = _budded ? 1.0 : 0.0;
    final spring = _budded ? GlassSprings.budOut : GlassSprings.budIn;
    final moving = stepSpring(_bud, target, spring, dt);
    if (!moving) _ticker.stop();
    setState(() {});
  }

  void _onQueryChanged(String next) {
    _budTimer?.cancel();
    setState(() {
      _query = next;
      if (next.isNotEmpty) _budded = false;
    });
    _wake();
    widget.onQueryChange?.call(next);
    _runAsyncLayers(next);
  }

  Future<void> _runAsyncLayers(String q) async {
    if (q.isEmpty && _selectedLayer == null) {
      setState(() => _remote.clear());
      return;
    }
    final gen = ++_searchGen;
    for (final l in widget.layers) {
      if (l.search == null) continue;
      if (_selectedLayer != null && _selectedLayer != l.value) continue;
      l.search!(q).then((items) {
        if (!mounted || gen != _searchGen) return;
        setState(() => _remote[l.value] = items);
      });
    }
  }

  int _rank(GlassSearchItem item, String q) {
    if (q.isEmpty) return 1;
    final t = item.label.toLowerCase();
    final lq = q.toLowerCase();
    if (t.startsWith(lq)) return 5;
    if (t.split(RegExp(r'[\s\-_./]+')).any((w) => w.startsWith(lq))) return 4;
    if (t.contains(lq)) return 3;
    if (item.keywords.any((k) => k.toLowerCase().contains(lq))) return 2;
    return 0;
  }

  List<({GlassSearchItem item, GlassSearchLayer layer, int score})>
      _computeResults() {
    final active = _query.isNotEmpty || _selectedLayer != null;
    if (!active) return const [];
    final out = <({GlassSearchItem item, GlassSearchLayer layer, int score})>[];
    for (final l in widget.layers) {
      if (_selectedLayer != null && l.value != _selectedLayer) continue;
      final pool = [...l.items, ...?_remote[l.value]];
      for (final item in pool) {
        final s = _rank(item, _query);
        if (s > 0) out.add((item: item, layer: l, score: s));
      }
    }
    out.sort((a, b) => b.score.compareTo(a.score));
    if (out.length > widget.limit) return out.sublist(0, widget.limit);
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final active = _query.isNotEmpty || _selectedLayer != null;
    final results = _computeResults();
    final chosenLayer = widget.layers
        .where((l) => l.value == _selectedLayer)
        .firstOrNull;

    final maxDroplets = math.min(
      4,
      math.min(
        widget.layers.length,
        ((widget.width - 120) / (_height + _gap)).floor().clamp(0, 4),
      ),
    );
    final budP = _bud.x.clamp(0.0, 1.0);
    final chain = [
      for (var i = 0; i < maxDroplets; i++)
        if (budP > 0.02)
          (
            x: widget.width * 0.5 -
                (_height * 0.5) -
                (maxDroplets - 1 - i) * (_height + _gap) * budP,
            r: (_height * 0.5) * lerpDoubleVal(0.35, 1.0, budP),
          ),
    ];

    final quick = (widget.tempo ?? GlassTempoController.current) == GlassTempo.quick;
    final animDur = Duration(milliseconds: quick ? 220 : 320);

    return SizedBox(
      width: widget.width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassLayer(
            material: widget.material,
            tint: widget.tint,
            blur: widget.blur,
            restHeight: _height,
            chainDroplets: chain,
            borderRadius: BorderRadius.circular(24),
            swell: false,
            pull: false,
            isButton: false,
            optics: GlassPresets.field,
            child: AnimatedSize(
              duration: animDur,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: _height,
                    child: Row(
                      children: [
                        const SizedBox(width: 16),
                        Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: tokens.text.withValues(alpha: 0.6),
                        ),
                        const SizedBox(width: 10),
                        if (chosenLayer != null) ...[
                          GestureDetector(
                            onTap: () => setState(() => _selectedLayer = null),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.accent.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    chosenLayer.label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: tokens.accent,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.close_rounded,
                                    size: 13,
                                    color: tokens.accent,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: TextField(
                            controller: _textController,
                            focusNode: _focusNode,
                            onChanged: _onQueryChanged,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: tokens.text,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              hintText: widget.placeholder,
                              hintStyle: TextStyle(
                                fontWeight: FontWeight.w400,
                                color: tokens.text.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                        ),
                        if (budP > 0.5)
                          for (var i = 0; i < maxDroplets; i++)
                            Padding(
                              padding: const EdgeInsets.only(right: _gap),
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedLayer = widget.layers[i].value;
                                    _budded = false;
                                  });
                                  _wake();
                                  _runAsyncLayers(_query);
                                },
                                child: Opacity(
                                  opacity: ((budP - 0.5) * 2.0).clamp(0.0, 1.0),
                                  child: SizedBox(
                                    width: _height - 4,
                                    height: _height - 4,
                                    child: Center(
                                      child: IconTheme.merge(
                                        data: IconThemeData(
                                          size: 18,
                                          color: tokens.text,
                                        ),
                                        child: widget.layers[i].icon,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            )
                        else if (_query.isNotEmpty)
                          IconButton(
                            onPressed: () {
                              _textController.clear();
                              _onQueryChanged('');
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: tokens.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (active) ...[
                    Container(
                      height: 1,
                      margin: const EdgeInsets.symmetric(horizontal: 14),
                      color: tokens.text.withValues(alpha: 0.08),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final l in widget.layers)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text(l.label),
                                  selected: _selectedLayer == l.value,
                                  onSelected: (sel) {
                                    setState(() {
                                      _selectedLayer = sel ? l.value : null;
                                    });
                                    _runAsyncLayers(_query);
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (results.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          widget.emptyMessage,
                          style: TextStyle(
                            fontSize: 14,
                            color: tokens.textMuted,
                          ),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 240),
                        child: ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                          itemCount: results.length,
                          itemBuilder: (context, idx) {
                            final r = results[idx];
                            return ListTile(
                              dense: true,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              leading: IconTheme.merge(
                                data: IconThemeData(
                                  size: 18,
                                  color: tokens.text,
                                ),
                                child: r.item.icon ?? r.layer.icon,
                              ),
                              title: Text(
                                r.item.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: tokens.text,
                                ),
                              ),
                              subtitle: r.item.description != null
                                  ? Text(
                                      r.item.description!,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: tokens.textMuted,
                                      ),
                                    )
                                  : null,
                              trailing: Text(
                                r.layer.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: tokens.textMuted,
                                ),
                              ),
                              onTap: r.item.disabled
                                  ? null
                                  : () async {
                                      await widget.onAction?.call(
                                        r.item,
                                        r.layer,
                                      );
                                      if (!mounted) return;
                                      _textController.clear();
                                      setState(() {
                                        _query = '';
                                        _selectedLayer = null;
                                      });
                                    },
                            );
                          },
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
