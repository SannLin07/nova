import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../domain/character_state.dart';
export '../domain/character_state.dart';

/// Owns semantic animation events, never renderer-specific controllers.
final class CharacterController extends ChangeNotifier {
  CharacterConfiguration _configuration = const CharacterConfiguration();
  CharacterConfiguration get configuration => _configuration;
  NovaMood _persistent = NovaMood.idle;
  final LinkedHashSet<String> _handled = LinkedHashSet();
  Timer? _reaction;
  bool _reacting = false;
  bool _disposed = false;
  void _publish(CharacterConfiguration value) {
    if (_disposed) {
      return;
    }
    _configuration = value;
    notifyListeners();
  }

  void setState(NovaMood mood, {bool immediate = false}) {
    if (mood == NovaMood.celebrating || mood == NovaMood.happy) {
      return;
    }
    _persistent = mood;
    if (immediate) {
      _reaction?.cancel();
      _reacting = false;
    }
    if (!_reacting &&
        (configuration.mood != mood || configuration.expression != null)) {
      _publish(configuration.copyWith(mood: mood, clearExpression: true));
    }
  }

  void setIdle() => setState(NovaMood.idle);
  void setWorking() => setState(NovaMood.working);
  void setThinking() => setState(NovaMood.thinking);
  void setTired() => setState(NovaMood.tired);
  void setWalking() => setState(NovaMood.walking);
  void setHappy(String eventId) => react(eventId, NovaMood.happy);
  void celebrate(String eventId) => react(eventId, NovaMood.celebrating);
  void react(
    String eventId,
    NovaMood mood, {
    Duration duration = const Duration(seconds: 2),
    NovaExpression? expression,
  }) {
    if (_disposed || !_handled.add(eventId)) {
      return;
    }
    if (_handled.length > 256) {
      _handled.remove(_handled.first);
    }
    _reaction?.cancel();
    _reacting = true;
    _publish(
      configuration.copyWith(
        mood: mood,
        eventId: eventId,
        expression: expression,
        clearExpression: expression == null,
      ),
    );
    _reaction = Timer(duration, () {
      _reacting = false;
      _publish(
        configuration.copyWith(mood: _persistent, clearExpression: true),
      );
    });
  }

  void updateEnergy(double energy) {
    final bounded = energy.clamp(0.0, 1.0);
    if (bounded != configuration.energy) {
      _publish(configuration.copyWith(energy: bounded));
    }
  }

  void setReducedMotion(bool value) =>
      _publish(configuration.copyWith(reducedMotion: value));
  @override
  void dispose() {
    _disposed = true;
    _reaction?.cancel();
    super.dispose();
  }
}
