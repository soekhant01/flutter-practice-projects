import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'assistive_touch_button.dart';
import 'assistive_touch_storage.dart';

/// One circle in the long-press quick menu.
class AssistiveTouchAction {
  const AssistiveTouchAction({
    required this.label,
    required this.icon,
    required this.onSelected,
    this.selectedIcon,
    this.isSelected = false,
  });

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final bool isSelected;
  final VoidCallback onSelected;
}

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
    this.quickActionsBuilder,
    this.bottomReserved = 0,
    this.edgeMargin = 8,
  });

  static const ValueKey<String> buttonKey = ValueKey('assistive_touch_button');
  static const ValueKey<String> visibilityKey =
  ValueKey('assistive_touch_visibility');

  /// Key of the i-th circle in the long-press menu (for tests).
  static ValueKey<String> quickActionKey(int index) =>
      ValueKey('assistive_touch_action_$index');

  final Widget child;
  final AssistiveTouchStorage storage;

  /// Builds the drawer panel. Call `close` to dismiss it.
  final Widget Function(BuildContext context, VoidCallback close) drawerBuilder;

  /// Called on every long press; returns the circles to show. Null disables
  /// the long-press menu.
  final List<AssistiveTouchAction> Function()? quickActionsBuilder;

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
  static const double _itemSize = 52;
  static const double _menuRadius = 92;

  late final AnimationController _snapController;
  late final CurvedAnimation _snapCurve;
  late final AnimationController _drawerController;
  late final AnimationController _menuController;
  List<AssistiveTouchAction> _menuActions = const [];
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

    _menuController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      reverseDuration: const Duration(milliseconds: 160),
    );

    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _snapCurve.dispose();
    _snapController.dispose();
    _drawerController.dispose();
    _menuController.dispose();
    super.dispose();
  }

  /// Android back closes the drawer first. (Observer ordering relative to the
  /// router is not something this demo has verified on-device.)
  @override
  Future<bool> didPopRoute() async {
    if (!_menuController.isDismissed) {
      _closeMenu();
      return true;
    }
    if (!_drawerController.isDismissed) {
      _closeDrawer();
      return true;
    }
    return false;
  }

  void _openDrawer() => _drawerController.forward();
  void _closeDrawer() => _drawerController.reverse();

  /// Tap: open the drawer; if the quick menu is showing, just close it.
  void _handleTap() {
    if (_menuController.isDismissed) {
      _openDrawer();
    } else {
      _closeMenu();
    }
  }

  void _openMenu() {
    final builder = widget.quickActionsBuilder;
    if (builder == null || !_drawerController.isDismissed) return;
    final actions = builder();
    if (actions.isEmpty) return;
    HapticFeedback.mediumImpact();
    setState(() => _menuActions = actions);
    _menuController.forward();
  }

  void _closeMenu() => _menuController.reverse();

  void _selectAction(AssistiveTouchAction action) {
    _closeMenu();
    action.onSelected();
  }

  /// Fan of circles on the side of the button that faces the screen centre.
  /// The whole fan is shifted (never squashed) to stay inside the safe area.
  List<Offset> _menuTargets(Offset buttonOffset, Size screen, EdgeInsets pad) {
    final n = _menuActions.length;
    final center = buttonOffset + const Offset(_size / 2, _size / 2);
    final inward = center.dx < screen.width / 2 ? 1.0 : -1.0;
    final spread = n > 1 ? 50.0 * (n - 1) : 0.0; // degrees between first/last
    final step = n > 1 ? spread / (n - 1) : 0.0;

    final raw = <Offset>[
      for (var i = 0; i < n; i++)
            () {
          final a = (-spread / 2 + step * i) * math.pi / 180;
          return center +
              Offset(inward * _menuRadius * math.cos(a),
                  _menuRadius * math.sin(a));
        }(),
    ];

    const half = _itemSize / 2;
    const labelRoom = 18.0;
    final minY = pad.top + half + 8;
    final maxY = screen.height - pad.bottom - half - labelRoom - 8;
    final top = raw.map((o) => o.dy).reduce(math.min);
    final bottom = raw.map((o) => o.dy).reduce(math.max);
    var dy = 0.0;
    if (top < minY) {
      dy = minY - top;
    } else if (bottom > maxY) {
      dy = maxY - bottom;
    }

    final minX = pad.left + 40.0;
    final maxX = screen.width - pad.right - 40.0;
    return [
      for (final o in raw)
        Offset(math.min(math.max(o.dx, minX), maxX), o.dy + dy),
    ];
  }

  Widget _buildMenuLayer(Offset buttonOffset, Size screen, EdgeInsets pad) {
    return AnimatedBuilder(
      animation: _menuController,
      builder: (context, _) {
        final t = _menuController.value;
        if (t == 0 || _menuActions.isEmpty) return const SizedBox.shrink();

        final center = buttonOffset + const Offset(_size / 2, _size / 2);
        final targets = _menuTargets(buttonOffset, screen, pad);
        final n = _menuActions.length;

        return Material(
          type: MaterialType.transparency, // builder context has no Material
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _closeMenu,
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.35 * t),
                  ),
                ),
              ),
              for (var i = 0; i < n; i++)
                _buildMenuItem(
                  context,
                  index: i,
                  count: n,
                  t: t,
                  from: center,
                  to: targets[i],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenuItem(
      BuildContext context, {
        required int index,
        required int count,
        required double t,
        required Offset from,
        required Offset to,
      }) {
    final action = _menuActions[index];
    final scheme = Theme.of(context).colorScheme;

    // Stagger: each circle starts slightly after the previous one.
    final start = (index / count) * 0.35;
    final local = ((t - start) / (1 - start)).clamp(0.0, 1.0).toDouble();
    final p = Curves.easeOutBack.transform(local);
    final pos = Offset.lerp(from, to, p)!;

    final selected = action.isSelected;
    return Positioned(
      left: pos.dx - 40,
      top: pos.dy - _itemSize / 2,
      width: 80,
      child: Opacity(
        opacity: local,
        child: Transform.scale(
          scale: 0.3 + 0.7 * p,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                key: AssistiveTouchScope.quickActionKey(index),
                color: selected ? scheme.primary : scheme.surface,
                shape: const CircleBorder(),
                elevation: 6,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _selectAction(action),
                  child: SizedBox(
                    width: _itemSize,
                    height: _itemSize,
                    child: Icon(
                      selected
                          ? (action.selectedIcon ?? action.icon)
                          : action.icon,
                      color: selected ? scheme.onPrimary : scheme.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
    if (!_menuController.isDismissed) _closeMenu();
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
                  Positioned.fill(
                    child: _buildMenuLayer(
                        offset, constraints.biggest, padding),
                  ),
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
                          onTap: _handleTap,
                          onLongPress: _openMenu,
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
