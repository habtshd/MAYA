import 'package:flutter/material.dart';

/// A modern, responsive 2D Color Board with free-moving thumbs for Saturation/Value
/// and Hue spectrum. Uses raw pointer events to ensure completely unhindered,
/// buttery-smooth dragging across the color canvas and rainbow slider.
class FreeMoveColorBoard extends StatefulWidget {
  final Color initialColor;
  final ValueChanged<Color> onColorChanged;
  final ValueChanged<String> onHexChanged;

  const FreeMoveColorBoard({
    super.key,
    required this.initialColor,
    required this.onColorChanged,
    required this.onHexChanged,
  });

  @override
  State<FreeMoveColorBoard> createState() => _FreeMoveColorBoardState();
}

class _FreeMoveColorBoardState extends State<FreeMoveColorBoard> {
  late double _hue;
  late double _saturation;
  late double _value;
  late TextEditingController _hexController;
  bool _isInternalUpdate = false;

  static const List<String> curatedSwatches = [
    // Bronze & Amber & Warm Tones
    '#CD7F32', '#B45309', '#D97706', '#EA580C', '#C2410C', '#DC2626',
    // Academic & Deep Blues
    '#0F172A', '#1E3A8A', '#1D4ED8', '#2563EB', '#0284C7', '#0369A1',
    // Forest & Emerald Greens
    '#14532D', '#166534', '#1B4332', '#15803D', '#10B981', '#0D9488',
    // Mulberry, Royal Purple & Slate
    '#4C1D95', '#6D28D9', '#7C3AED', '#86198F', '#334155', '#1E293B',
  ];

  @override
  void initState() {
    super.initState();
    _hexController = TextEditingController();
    _syncFromColor(widget.initialColor, updateText: true);
  }

  @override
  void didUpdateWidget(covariant FreeMoveColorBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialColor != oldWidget.initialColor && !_isInternalUpdate) {
      _syncFromColor(widget.initialColor, updateText: true);
    }
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  void _syncFromColor(Color color, {bool updateText = false}) {
    final hsv = HSVColor.fromColor(color);
    _hue = hsv.hue;
    _saturation = hsv.saturation;
    _value = hsv.value;
    if (updateText) {
      _hexController.text = _formatHex(color);
    }
  }

  String _formatHex(Color color) {
    final r = (color.r * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final g = (color.g * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final b = (color.b * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    return '#$r$g$b'.toUpperCase();
  }

  Color get _currentColor {
    return HSVColor.fromAHSV(1.0, _hue, _saturation, _value).toColor();
  }

  void _notifyChange() {
    final color = _currentColor;
    final hex = _formatHex(color);
    _isInternalUpdate = true;
    _hexController.text = hex;
    widget.onColorChanged(color);
    widget.onHexChanged(hex);
    _isInternalUpdate = false;
  }

  void _handle2dPointer(Offset localPosition, double width, double height) {
    final sat = (localPosition.dx / width).clamp(0.0, 1.0);
    final val = (1.0 - (localPosition.dy / height)).clamp(0.0, 1.0);
    setState(() {
      _saturation = sat;
      _value = val;
    });
    _notifyChange();
  }

  void _handleHuePointer(double localX, double width) {
    final ratio = (localX / width).clamp(0.0, 1.0);
    setState(() {
      _hue = (ratio * 360.0).clamp(0.0, 360.0);
    });
    _notifyChange();
  }

  void _handleHexSubmitted(String input) {
    String clean = input.replaceAll('#', '').trim();
    if (clean.length == 6) {
      final val = int.tryParse('FF$clean', radix: 16);
      if (val != null) {
        final newColor = Color(val);
        setState(() {
          _syncFromColor(newColor, updateText: false);
        });
        _notifyChange();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentColor = _currentColor;
    final pureHueColor = HSVColor.fromAHSV(1.0, _hue, 1.0, 1.0).toColor();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. FREE-MOVING 2D SATURATION & VALUE CANVAS
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 180,
              width: double.infinity,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final height = constraints.maxHeight;

                  final thumbLeft = (_saturation * width - 11).clamp(0.0, width - 22);
                  final thumbTop = ((1.0 - _value) * height - 11).clamp(0.0, height - 22);

                  return Listener(
                    key: const Key('free_move_2d_canvas'),
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (e) => _handle2dPointer(e.localPosition, width, height),
                    onPointerMove: (e) => _handle2dPointer(e.localPosition, width, height),
                    child: Stack(
                      children: [
                        // Layer 1: Pure Hue base
                        Positioned.fill(
                          child: ColoredBox(color: pureHueColor),
                        ),
                        // Layer 2: Horizontal White -> Transparent gradient
                        Positioned.fill(
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [Colors.white, Color(0x00FFFFFF)],
                              ),
                            ),
                          ),
                        ),
                        // Layer 3: Vertical Transparent -> Black gradient
                        Positioned.fill(
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0x00000000), Colors.black],
                              ),
                            ),
                          ),
                        ),
                        // Layer 4: Free-Moving Thumb
                        Positioned(
                          left: thumbLeft,
                          top: thumbTop,
                          child: IgnorePointer(
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: currentColor,
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.4),
                                    blurRadius: 5,
                                    offset: const Offset(0, 1.5),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 2. FREE-MOVING HUE SPECTRUM SLIDER
          SizedBox(
            height: 22,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final thumbLeft = ((_hue / 360.0) * width - 11).clamp(0.0, width - 22);

                return Listener(
                  key: const Key('free_move_hue_slider'),
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (e) => _handleHuePointer(e.localPosition.dx, width),
                  onPointerMove: (e) => _handleHuePointer(e.localPosition.dx, width),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Stack(
                      children: [
                        // Rainbow track
                        Positioned.fill(
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xFFFF0000),
                                  Color(0xFFFFFF00),
                                  Color(0xFF00FF00),
                                  Color(0xFF00FFFF),
                                  Color(0xFF0000FF),
                                  Color(0xFFFF00FF),
                                  Color(0xFFFF0000),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Hue Thumb
                        Positioned(
                          left: thumbLeft,
                          top: 0,
                          child: IgnorePointer(
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: pureHueColor,
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.4),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // 3. COLOR DETAILS & CURATED SWATCH MATRIX
          Row(
            children: [
              // Live Swatch Circle with Icon
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: currentColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: const Icon(Icons.school_rounded, size: 19, color: Colors.white),
              ),
              const SizedBox(width: 10),

              // Hex Code Input
              SizedBox(
                width: 110,
                child: TextField(
                  controller: _hexController,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'monospace',
                    color: Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: 'HEX CODE',
                    labelStyle: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF64748B),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFCD7F32), width: 1.5),
                    ),
                  ),
                  onSubmitted: _handleHexSubmitted,
                  onChanged: (val) {
                    if (val.trim().length >= 6) {
                      _handleHexSubmitted(val);
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),

              // Live Icon Tint Preview
              Tooltip(
                message: 'Live icon tint for this color',
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: currentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: currentColor.withValues(alpha: 0.28)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.palette_outlined, size: 16, color: currentColor),
                      const SizedBox(width: 4),
                      Icon(Icons.stars_rounded, size: 16, color: currentColor),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Quick Institutional Swatches Row
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final hex in curatedSwatches)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () {
                              _handleHexSubmitted(hex);
                            },
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: _parseHex(hex),
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(
                                  color: _hexController.text.trim().toUpperCase() == hex
                                      ? Colors.black
                                      : Colors.white,
                                  width: _hexController.text.trim().toUpperCase() == hex ? 2.5 : 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 2,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: _hexController.text.trim().toUpperCase() == hex
                                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _parseHex(String hex) {
    String clean = hex.replaceAll('#', '').trim();
    if (clean.length == 6) {
      final val = int.tryParse('FF$clean', radix: 16);
      if (val != null) return Color(val);
    }
    return Colors.grey;
  }
}
