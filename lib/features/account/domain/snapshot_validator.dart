import 'dart:convert';

import 'cloud_account.dart';

abstract final class SnapshotValidator {
  static void validate(String raw) {
    try {
      if (utf8.encode(raw).length > 450000) {
        throw const FormatException();
      }
      final j = jsonDecode(raw) as Map<String, dynamic>;
      if (j['version'] != 1 ||
          j['name'] is! String ||
          (j['name'] as String).length > 30) {
        throw const FormatException();
      }
      for (final key in ['xp', 'streak', 'goal', 'duration', 'remaining']) {
        if (j[key] is! int || (j[key] as int) < 0) {
          throw const FormatException();
        }
      }
      if (![15, 25, 45, 60, 90, 120].contains(j['goal']) ||
          ![15, 25, 45, 60].contains(j['duration']) ||
          (j['remaining'] as int) > (j['duration'] as int) * 60) {
        throw const FormatException();
      }
      for (final key in ['animations', 'haptics', 'sound', 'reminders']) {
        if (j[key] is! bool) {
          throw const FormatException();
        }
      }
      if (j['focusPaused'] != null && j['focusPaused'] is! bool) {
        throw const FormatException();
      }
      for (final key in ['day', 'theme', 'outfit']) {
        if (j[key] is! String) {
          throw const FormatException();
        }
      }
      for (final key in ['lastActive', 'deadline']) {
        if (j[key] != null && DateTime.tryParse(j[key] as String) == null) {
          throw const FormatException();
        }
      }
      if (j['displayTheme'] != null &&
          !['dark', 'light', 'system'].contains(j['displayTheme'])) {
        throw const FormatException();
      }
      for (final key in ['activity', 'missionActivity']) {
        final entries = j[key] as Map<String, dynamic>;
        for (final e in entries.entries) {
          if (DateTime.tryParse(e.key) == null ||
              e.value is! int ||
              (e.value as int) < 0) {
            throw const FormatException();
          }
        }
      }
      final ids = <String>{};
      for (final value in j['missions'] as List) {
        final m = value as Map<String, dynamic>;
        if (m['id'] is! String ||
            !ids.add(m['id'] as String) ||
            m['title'] is! String ||
            m['category'] is! String ||
            m['reward'] is! int ||
            (m['reward'] as int) < 0 ||
            m['done'] is! bool) {
          throw const FormatException();
        }
      }
      for (final value in j['history'] as List) {
        final h = value as Map<String, dynamic>;
        if ((h['date'] as String).length < 16 ||
            DateTime.tryParse(h['date'] as String) == null ||
            h['minutes'] is! int ||
            (h['minutes'] as int) < 0 ||
            h['xp'] is! int ||
            (h['xp'] as int) < 0) {
          throw const FormatException();
        }
      }
    } catch (_) {
      throw const CloudFailure(
        'This backup is invalid or too large. Your local progress has not been changed.',
      );
    }
  }
}
