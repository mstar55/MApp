// bubble.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as fmap;
import 'package:latlong2/latlong.dart' as ll;

class FloatingBubble extends StatefulWidget {
  final Widget icon;
  final ValueNotifier<double> zoomNotifier;
  final ValueNotifier<bool> highlightNotifier;
  final ll.LatLng position;
  final ValueNotifier<fmap.LatLngBounds?> boundsN;
  final Animation<double> idleAnim;
  final String meta;
  final String description;

  const FloatingBubble({
    super.key,
    required this.icon,
    required this.zoomNotifier,
    required this.highlightNotifier,
    required this.position,
    required this.boundsN,
    required this.idleAnim,
    required this.meta,
    required this.description,
  });

  @override
  State<FloatingBubble> createState() => _FloatingBubbleState();
}

class _FloatingBubbleState extends State<FloatingBubble> {
  bool _isSelected = false;
  DateTime? _cooldownUntil;
  bool get _tipCooldown =>
      _cooldownUntil != null && DateTime.now().isBefore(_cooldownUntil!);

  double _seed(ll.LatLng p) =>
      ((p.latitude * 9973 + p.longitude * 7919) % math.pi).abs();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.idleAnim,
        widget.zoomNotifier,
        widget.highlightNotifier,
        widget.boundsN,
      ]),
      builder: (context, _) {
        final bounds = widget.boundsN.value;
        final inView = bounds == null ? true : bounds.contains(widget.position);
        if (!inView) return const SizedBox.shrink();

        final zoom = widget.zoomNotifier.value;
        final highlight = widget.highlightNotifier.value;

        // Visual sizes
        final double baseSize = zoom >= 18 ? (highlight ? 120 : 90) : 90;
        final double openSize = 180;

        // Gentle wobble
        final animate = highlight || _isSelected;
        final t = animate ? widget.idleAnim.value : 0.0;
        final amp = animate ? 5.0 : 0.0;
        final sx = _seed(widget.position) + t * math.pi;
        final sy = _seed(widget.position) + 1.2345 + t * math.pi;
        final dx = amp * math.sin(sx);
        final dy = amp * math.cos(sy);

        // Scale instead of resizing. Anchor at bottom-left so growth is +X and -Y.
        final double closedScale = (baseSize / openSize).clamp(0.2, 1.0);
        final double targetScale = _isSelected ? 1.0 : closedScale;

        return RepaintBoundary(
          child: Center(
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              tween: Tween<double>(end: targetScale),
              builder: (context, scale, _) {
                return SizedBox(
                  // Fixed maximum hitbox so closing is easy when open
                  width: openSize,
                  height: openSize,
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Transform.translate(
                      // Keep the float motion
                      offset: Offset(dx, dy),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (!_isSelected && !_tipCooldown) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Double tap a bubble to trace a safe path',
                                ),
                                duration: Duration(seconds: 3),
                              ),
                            );
                            _cooldownUntil = DateTime.now()
                                .add(const Duration(seconds: 15));
                          }
                          setState(() => _isSelected = !_isSelected);
                        },
                        child: Tooltip(
                          message: widget.meta,
                          child: Transform.scale(
                            scale: scale,
                            alignment: Alignment.bottomLeft,
                            child: Container(
                              width: openSize,
                              height: openSize,
                              padding: _isSelected
                                  ? const EdgeInsets.all(12)
                                  : EdgeInsets.zero,
                              decoration: BoxDecoration(
                                color: _isSelected
                                    ? Colors.white
                                    : Colors.blue[100],
                                borderRadius: BorderRadius.circular(
                                  _isSelected ? 18 : 80,
                                ),
                                boxShadow: highlight
                                    ? [
                                  BoxShadow(
                                    color: Colors.amberAccent.shade100,
                                    blurRadius: 3,
                                    spreadRadius: 10,
                                  ),
                                ]
                                    : const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 6,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 180),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                layoutBuilder:
                                    (currentChild, previousChildren) {
                                  return Stack(
                                    fit: StackFit.expand,
                                    children: <Widget>[
                                      ...previousChildren,
                                      if (currentChild != null) currentChild,
                                    ],
                                  );
                                },
                                child: _isSelected
                                    ? _BubbleTextContent(
                                  key: const ValueKey('open'),
                                  title: widget.meta,
                                  description: widget.description,
                                )
                                    : _BubbleIconContent(
                                  key: const ValueKey('closed'),
                                  child: widget.icon,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _BubbleIconContent extends StatelessWidget {
  final Widget child;
  const _BubbleIconContent({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return IconTheme(
      data: const IconThemeData(color: Colors.black87, size: 20),
      child: DefaultTextStyle(
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _BubbleTextContent extends StatelessWidget {
  final String title;
  final String description;

  const _BubbleTextContent({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          // Scrollable description
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Text(
                description,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 12.5,
                  height: 1.25,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
