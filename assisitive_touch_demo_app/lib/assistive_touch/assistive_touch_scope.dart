import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'assistive_touch_button.dart';
import 'assistive_touch_storage.dart';

/// Hosts ONE floating button above the whole app. Place it in
/// `MaterialApp.router(builder: ...)`; it is independent of routes/screens.
///
/// NOTE: the builder context is above the Navigator and Scaffold, so
/// `Scaffold.of(context).openDrawer()` is not available here. The scope
/// therefore renders its own drawer layer (scrim + sliding panel) from
/// [drawerBuilder].
class AssistiveTouchScope extends StatefulWidget {
  const AssistiveTouchScope({
    super.key,
    required this.child,
    required this.storage,
    required this.drawerBuilder,
    this.bottomReserved = 0,
    this.edgeMargin = 8,
  });

  static const ValueKey<String> buttonKey = ValueKey('assistive_touch_button');
  static const ValueKey<String> visibilityKey =
      ValueKey('assistive_touch_visibility');

  final Widget child;
  final AssistiveTouchStorage storage;

  /// Builds the drawer panel. Call `close` to dismiss it.
  final Widget Function(BuildContext context, VoidCallback close) drawerBuilder;

  /// Height of the bottom navigation bar (excluding the system inset). The
  /// button can never rest on top of it.
  final double bottomReserved;

  /// Gap between the button and the screen edges.
  final double edgeMargin;

  @override
  State<AssistiveTouchScope> createState() => _AssistiveTouchScopeState();
}

class _Bounds {
  const _Bounds(this.minX, this.maxX, this.minY, this.maxY);

  final double minX;
  final double maxX;
  final double minY;
  final double maxY;

  Offset resting(bool isLeft, double fraction) => Offset(
        isLeft ? minX : maxX,
        minY + (maxY - minY) * fraction,
      );

  Offset clamp(Offset o) => Offset(
        math.min(math.max(o.dx, minX), maxX),
        math.min(math.max(o.dy, minY), maxY),
      );
}

class _AssistiveTouchScopeState extends State<AssistiveTouchScope>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const double _size = AssistiveTouchButton.defaultSize;

  late final AnimationController _snapController;
  late final CurvedAnimation _snapCurve;
  late final AnimationController _drawerController;
  Animation<Offset>? _snapAnimation;

  late bool _isLeft;
  late double _verticalFraction;
  Offset _liveOffset = Offset.zero;
  bool _isDragging = false;
  _Bounds _bounds = const _Bounds(0, 0, 0, 0);

  @override
  void initState() {
    super.initState();
    final saved = widget.storage.read();
    _isLeft = saved.isLeft;
    _verticalFraction = saved.verticalFraction;

    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..addListener(_onSnapTick);
    _snapCurve =
        CurvedAnimation(parent: _snapController, curve: Curves.easeOutCubic);

    _drawerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      reverseDuration: const Duration(milliseconds: 220),
    )..addStatusListener((_) {
        if (mounted) setState(() {}); // toggles button visibility
      });

    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _snapCurve.dispose();
    _snapController.dispose();
    _drawerController.dispose();
    super.dispose();
  }

  /// Android back closes the drawer first. (Observer ordering relative to the
  /// router is not something this demo has verified on-device.)
  @override
  Future<bool> didPopRoute() async {
    if (!_drawerController.isDismissed) {
      _closeDrawer();
      return true;
    }
    return false;
  }

  void _openDrawer() => _drawerController.forward();
  void _closeDrawer() => _drawerController.reverse();

  _Bounds _computeBounds(Size size, EdgeInsets padding) {
    final m = widget.edgeMargin;
    final minX = padding.left + m;
    final maxX = math.max(minX, size.width - padding.right - m - _size);
    final minY = padding.top + m;
    final maxY = math.max(
      minY,
      size.height - padding.bottom - widget.bottomReserved - m - _size,
    );
    return _Bounds(minX, maxX, minY, maxY);
  }

  Offset _currentOffset() {
    if (_isDragging || _snapController.isAnimating) return _liveOffset;
    return _bounds.resting(_isLeft, _verticalFraction);
  }

  void _onSnapTick() {
    final anim = _snapAnimation;
    if (anim == null) return;
    setState(() => _liveOffset = anim.value);
  }

  void _onPanStart(DragStartDetails details) {
    final start = _currentOffset(); // read before stopping the animation
    _snapController.stop();
    setState(() {
      _isDragging = true;
      _liveOffset = start;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() => _liveOffset = _bounds.clamp(_liveOffset + details.delta));
  }

  void _onPanEnd([DragEndDetails? _]) {
    final b = _bounds;
    final snapLeft = _liveOffset.dx < (b.minX + b.maxX) / 2;
    final targetY = math.min(math.max(_liveOffset.dy, b.minY), b.maxY);
    final target = Offset(snapLeft ? b.minX : b.maxX, targetY);
    final fraction =
        b.maxY > b.minY ? (targetY - b.minY) / (b.maxY - b.minY) : 0.5;

    setState(() {
      _isDragging = false;
      _isLeft = snapLeft;
      _verticalFraction = fraction;
      _snapAnimation =
          Tween<Offset>(begin: _liveOffset, end: target).animate(_snapCurve);
    });
    _snapController.forward(from: 0);

    unawaited(widget.storage.write(
      AssistiveTouchPosition(isLeft: snapLeft, verticalFraction: fraction),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);

    return Stack(
      children: [
        Positioned.fill(child: widget.child),
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, constraints) {
              _bounds = _computeBounds(constraints.biggest, padding);
              final offset = _currentOffset();
              final visible = _drawerController.isDismissed;

              return Stack(
                children: [
                  Positioned(
                    left: offset.dx,
                    top: offset.dy,
                    child: AnimatedOpacity(
                      key: AssistiveTouchScope.visibilityKey,
                      opacity: visible ? 1 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: IgnorePointer(
                        ignoring: !visible,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _openDrawer,
                          onPanStart: _onPanStart,
                          onPanUpdate: _onPanUpdate,
                          onPanEnd: _onPanEnd,
                          onPanCancel: _onPanEnd,
                          child: AssistiveTouchButton(
                            key: AssistiveTouchScope.buttonKey,
                            isDragging: _isDragging,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Positioned.fill(child: _buildDrawerLayer()),
      ],
    );
  }

  Widget _buildDrawerLayer() {
    return AnimatedBuilder(
      animation: _drawerController,
      builder: (context, _) {
        final t = _drawerController.value;
        if (t == 0) return const SizedBox.shrink();
        final slide = Curves.easeOutCubic.transform(t);
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _closeDrawer,
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.45 * t),
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: FractionalTranslation(
                translation: Offset(-(1 - slide), 0),
                child: widget.drawerBuilder(context, _closeDrawer),
              ),
            ),
          ],
        );
      },
    );
  }
}
