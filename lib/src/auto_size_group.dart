import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Controller that synchronizes the font size of multiple [AutoSizeText]
/// widgets so they all render at the smallest font size any member needs.
class AutoSizeGroup {
  /// Creates an [AutoSizeGroup].
  AutoSizeGroup();

  final Map<State, double> _listeners = <State, double>{};
  final Map<State, VoidCallback> _notifiers = <State, VoidCallback>{};

  double _fontSize = double.infinity;

  /// The current shared font size of the group, or [double.infinity] if the
  /// group has no members yet.
  double get fontSize => _fontSize;

  /// Updates [member]'s preferred font size and notifies other members if the
  /// group minimum changed.
  void updateFontSize(
    State member,
    double fontSize,
    VoidCallback notifyMember,
  ) {
    final bool hadMember = _listeners.containsKey(member);
    final double? previousMemberSize = _listeners[member];
    _notifiers[member] = notifyMember;

    if (hadMember && previousMemberSize == fontSize) {
      return;
    }

    _listeners[member] = fontSize;
    final double nextMin = _computeMinFontSize();
    if (nextMin != _fontSize) {
      _fontSize = nextMin;
      _scheduleNotify(exclude: member);
    }
  }

  /// Removes [member] from the group and notifies remaining members if the
  /// group minimum changed.
  void remove(State member) {
    final bool removed = _listeners.remove(member) != null;
    _notifiers.remove(member);
    if (!removed) {
      return;
    }

    final double nextMin = _computeMinFontSize();
    if (nextMin != _fontSize) {
      _fontSize = nextMin;
      _scheduleNotify();
    }
  }

  double _computeMinFontSize() {
    if (_listeners.isEmpty) {
      return double.infinity;
    }
    return _listeners.values.fold<double>(double.infinity, math.min);
  }

  void _scheduleNotify({State? exclude}) {
    final SchedulerPhase phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _notifyOthers(exclude: exclude);
      });
    } else {
      scheduleMicrotask(() {
        _notifyOthers(exclude: exclude);
      });
    }
  }

  void _notifyOthers({State? exclude}) {
    final List<State> members = _listeners.keys.toList(growable: false);
    for (final State member in members) {
      if (member == exclude || !member.mounted) {
        continue;
      }
      _notifiers[member]?.call();
    }
  }
}
