import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../painters/crop_overlay_painter.dart';

/// Draggable/resizable crop frame laid over a camera preview.
/// [rect] and [onChanged] use fractions (0..1) of the widget's size.
class CropOverlay extends StatefulWidget {
  const CropOverlay({super.key, required this.rect, required this.onChanged});

  final Rect rect;
  final ValueChanged<Rect> onChanged;

  @override
  State<CropOverlay> createState() => _CropOverlayState();
}

enum _Drag { none, move, topLeft, topRight, bottomLeft, bottomRight }

class _CropOverlayState extends State<CropOverlay> {
  static const double _grab = 32;
  static const double _minFraction = 0.15;

  _Drag _mode = _Drag.none;

  _Drag _hitTest(Offset p, Rect r) {
    if ((p - r.topLeft).distance < _grab) return _Drag.topLeft;
    if ((p - r.topRight).distance < _grab) return _Drag.topRight;
    if ((p - r.bottomLeft).distance < _grab) return _Drag.bottomLeft;
    if ((p - r.bottomRight).distance < _grab) return _Drag.bottomRight;
    return r.contains(p) ? _Drag.move : _Drag.none;
  }

  Rect _apply(Rect r, Offset delta, Size size) {
    if (size.width <= 0 || size.height <= 0) {
      return r;
    }
    final dx = delta.dx / size.width;
    final dy = delta.dy / size.height;
    var l = r.left;
    var t = r.top;
    var rt = r.right;
    var b = r.bottom;
    switch (_mode) {
      case _Drag.move:
        final mx = (l + dx).clamp(0.0, math.max(0.0, 1.0 - r.width));
        final my = (t + dy).clamp(0.0, math.max(0.0, 1.0 - r.height));
        return Rect.fromLTWH(mx, my, r.width, r.height);
      case _Drag.topLeft:
        l = (l + dx).clamp(0.0, math.max(0.0, rt - _minFraction));
        t = (t + dy).clamp(0.0, math.max(0.0, b - _minFraction));
      case _Drag.topRight:
        rt = (rt + dx).clamp(math.min(1.0, l + _minFraction), 1.0);
        t = (t + dy).clamp(0.0, math.max(0.0, b - _minFraction));
      case _Drag.bottomLeft:
        l = (l + dx).clamp(0.0, math.max(0.0, rt - _minFraction));
        b = (b + dy).clamp(math.min(1.0, t + _minFraction), 1.0);
      case _Drag.bottomRight:
        rt = (rt + dx).clamp(math.min(1.0, l + _minFraction), 1.0);
        b = (b + dy).clamp(math.min(1.0, t + _minFraction), 1.0);
      case _Drag.none:
        return r;
    }
    return Rect.fromLTRB(l, t, rt, b);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      final pixelRect = Rect.fromLTRB(
        widget.rect.left * size.width,
        widget.rect.top * size.height,
        widget.rect.right * size.width,
        widget.rect.bottom * size.height,
      );
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (d) => _mode = _hitTest(d.localPosition, pixelRect),
        onPanUpdate: (d) {
          if (_mode != _Drag.none) {
            widget.onChanged(_apply(widget.rect, d.delta, size));
          }
        },
        onPanEnd: (_) => _mode = _Drag.none,
        onPanCancel: () => _mode = _Drag.none,
        child: CustomPaint(
          size: size,
          painter: CropOverlayPainter(
            rect: pixelRect,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    },
  );
}
