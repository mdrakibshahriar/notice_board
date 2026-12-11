import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DebugFailureSwitch {
  bool _isArmed = false;

  bool get isArmed => kDebugMode && _isArmed;

  void failNextRequest() {
    if (kDebugMode) {
      _isArmed = true;
    }
  }

  bool consumeFailure() {
    if (!kDebugMode || !_isArmed) {
      return false;
    }
    _isArmed = false;
    return true;
  }
}

final debugFailureSwitchProvider = Provider<DebugFailureSwitch>(
  (ref) => throw StateError('DebugFailureSwitch must be overridden in main.'),
);
