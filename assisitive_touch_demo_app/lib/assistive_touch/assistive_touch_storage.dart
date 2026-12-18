import 'package:shared_preferences/shared_preferences.dart';

/// Resting position of the button, stored resolution-independently:
/// which edge it sits on, and how far down the usable height it is (0..1).
class AssistiveTouchPosition {
  const AssistiveTouchPosition({
    required this.isLeft,
    required this.verticalFraction,
  });

  static const AssistiveTouchPosition defaultPosition =
      AssistiveTouchPosition(isLeft: false, verticalFraction: 0.65);

  final bool isLeft;
  final double verticalFraction;
}

class AssistiveTouchStorage {
  AssistiveTouchStorage(this._prefs);

  static const String isLeftKey = 'assistive_touch.is_left';
  static const String verticalKey = 'assistive_touch.dy';

  final SharedPreferences _prefs;

  AssistiveTouchPosition read() {
    final isLeft = _prefs.getBool(isLeftKey);
    final dy = _prefs.getDouble(verticalKey);
    if (isLeft == null && dy == null) {
      return AssistiveTouchPosition.defaultPosition;
    }
    return AssistiveTouchPosition(
      isLeft: isLeft ?? false,
      verticalFraction: (dy ?? 0.65).clamp(0.0, 1.0).toDouble(),
    );
  }

  Future<void> write(AssistiveTouchPosition position) async {
    await _prefs.setBool(isLeftKey, position.isLeft);
    await _prefs.setDouble(verticalKey, position.verticalFraction);
  }
}
