import '../features/character/presentation/character_controller.dart';
export '../features/character/domain/character_state.dart';

import 'dart:async';
import 'dart:convert';

import 'reward_event.dart';
import 'cosmic_world.dart';

import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../features/account/domain/snapshot_validator.dart';
import '../features/account/domain/cloud_account.dart';

abstract interface class NovaRepository {
  Future<String?> read();
  Future<void> write(String value);
}

abstract interface class RecoverableNovaRepository implements NovaRepository {
  Future<void> restoreWithRecovery(String value);
}

final class HiveNovaRepository implements RecoverableNovaRepository {
  HiveNovaRepository({this._box});
  Box<String>? _box;
  Future<Box<String>> _open() async {
    if (_box != null) {
      return _box!;
    }
    await Hive.initFlutter();
    return _box ??= await Hive.openBox<String>('nova_v1');
  }

  @override
  Future<String?> read() async => (await _open()).get('universe');
  @override
  Future<void> write(String value) async =>
      (await _open()).put('universe', value);
  @override
  Future<void> restoreWithRecovery(String value) async {
    SnapshotValidator.validate(value);
    final box = await _open();
    final existing = box.get('universe');
    if (existing != null) {
      await box.put('recovery-before-restore', existing);
    }
    await box.put('universe', value);
  }
}

final class Mission {
  Mission({
    required this.id,
    required this.title,
    required this.category,
    this.reward = 40,
    this.done = false,
  });
  final String id;
  final String title;
  final String category;
  final int reward;
  bool done;
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'reward': reward,
    'done': done,
  };
  factory Mission.fromJson(Map<String, dynamic> j) => Mission(
    id: j['id'] as String,
    title: j['title'] as String,
    category: j['category'] as String,
    reward: j['reward'] as int,
    done: j['done'] as bool,
  );
}

final class NovaStore extends ChangeNotifier {
  NovaStore(this.repository, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now {
    character.addListener(_characterChanged);
  }
  final NovaRepository repository;
  final DateTime Function() clock;
  bool _disposed = false;
  bool loading = true;
  bool loadFailed = false;
  String? error;
  String name = 'Explorer';
  int xp = 0;
  int streak = 0;
  String? lastActive;
  int goal = 45;
  bool animations = true;
  bool haptics = true;
  bool sound = false;
  bool reminders = true;
  String theme = 'Nebula';
  String displayTheme = 'dark';
  String outfit = 'Original';
  String day = '';
  List<Mission> missions = [];
  List<Map<String, dynamic>> history = [];
  Map<String, int> activity = {};
  Map<String, int> missionActivity = {};
  int duration = 25;
  int remaining = 1500;
  bool running = false;
  bool paused = false;
  bool resting = false;
  NovaRewardEvent? latestReward;
  int _rewardSequence = 0;
  int _discoverySequence = 0;
  double get focusProgress => (1 - remaining / (duration * 60)).clamp(0, 1);
  double get companionEnergy => resting
      ? .15
      : running
      ? .35 + focusProgress * .65
      : paused
      ? .4
      : .75;
  Set<NovaAchievement> get achievements => {
    if (xp > 0) NovaAchievement.firstSteps,
    if (history.isNotEmpty) NovaAchievement.inTheFlow,
    if (streak >= 3) NovaAchievement.onARoll,
    if (level >= 5) NovaAchievement.spaceAdventurer,
  };
  DateTime? deadline;
  Timer? _ticker;
  final CharacterController character = CharacterController();
  NovaMood get mood => character.configuration.mood;
  set mood(NovaMood value) => character.setState(value);
  void _characterChanged() {
    if (!_disposed && !loading) {
      notifyListeners();
    }
  }

  String message = 'Ready for a little cosmic progress?';
  Future<void> _writes = Future.value();
  int get level => xp ~/ 250 + 1;
  int get completed => missions.where((m) => m.done).length;
  int get todayMinutes => activity[dateKey(clock())] ?? 0;
  int get todayXp =>
      missions.where((m) => m.done).fold(0, (a, m) => a + m.reward) +
      history
          .where((s) => (s['date'] as String).startsWith(dateKey(clock())))
          .fold<int>(0, (a, s) => a + (s['xp'] as int));
  static String dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  List<Mission> _defaults() => [
    Mission(
      id: 'learn',
      title: 'Learn something new',
      category: 'Learning · 45 min',
      reward: 60,
    ),
    Mission(
      id: 'read',
      title: 'Get lost in a good book',
      category: 'Mindfulness · 10 pages',
    ),
    Mission(id: 'move', title: 'Move your body', category: 'Wellness · 20 min'),
    Mission(
      id: 'english',
      title: 'Practice a little English',
      category: 'Learning · 15 min',
    ),
    Mission(
      id: 'important',
      title: 'Make your big move',
      category: 'Personal · One important task',
      reward: 60,
    ),
  ];
  Future<void> load() async {
    loading = true;
    loadFailed = false;
    error = null;
    notifyListeners();
    try {
      final raw = await repository.read();
      if (_disposed) {
        return;
      }
      if (raw != null) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        if (j['version'] != 1) {
          throw const FormatException('Unsupported save version');
        }
        name = j['name'] as String;
        xp = j['xp'] as int;
        streak = j['streak'] as int;
        lastActive = j['lastActive'] as String?;
        day = j['day'] as String;
        missions = (j['missions'] as List)
            .map((v) => Mission.fromJson(Map<String, dynamic>.from(v as Map)))
            .toList();
        history = (j['history'] as List)
            .map((v) => Map<String, dynamic>.from(v as Map))
            .toList();
        activity = Map<String, int>.from(j['activity'] as Map);
        missionActivity = Map<String, int>.from(j['missionActivity'] as Map);
        goal = j['goal'] as int;
        animations = j['animations'] as bool;
        haptics = j['haptics'] as bool;
        sound = j['sound'] as bool;
        reminders = j['reminders'] as bool;
        theme = j['theme'] as String;
        final storedTheme = j['displayTheme'];
        displayTheme = ['dark', 'light', 'system'].contains(storedTheme)
            ? storedTheme as String
            : 'dark';
        outfit = j['outfit'] as String;
        duration = j['duration'] as int;
        remaining = j['remaining'] as int;
        deadline = DateTime.tryParse(j['deadline'] as String? ?? '');
        running = deadline != null;
        paused =
            !running &&
            (j['focusPaused'] as bool? ?? remaining < duration * 60);
      }
      rollover();
      if (running) {
        character.setWorking();
        _startTicker();
        tick();
      } else {
        character.setState(paused ? NovaMood.paused : NovaMood.idle);
      }
    } catch (_) {
      loadFailed = true;
      error = 'Your saved universe could not be opened. Retry to keep your data safe.';
    }
    loading = false;
    if (!loadFailed) {
      save();
      await flush();
    }
    if (!_disposed) {
      notifyListeners();
    }
  }

  void rollover() {
    final today = dateKey(clock());
    if (day == today) {
      return;
    }
    day = today;
    missions = missions.isEmpty
        ? _defaults()
        : missions
              .map(
                (m) => Mission(
                  id: m.id,
                  title: m.title,
                  category: m.category,
                  reward: m.reward,
                ),
              )
              .toList();
  }

  Map<String, dynamic> _json() => {
    'version': 1,
    'name': name,
    'xp': xp,
    'streak': streak,
    'lastActive': lastActive,
    'day': day,
    'missions': missions.map((m) => m.toJson()).toList(),
    'history': history,
    'activity': activity,
    'missionActivity': missionActivity,
    'goal': goal,
    'animations': animations,
    'haptics': haptics,
    'sound': sound,
    'reminders': reminders,
    'theme': theme,
    'displayTheme': displayTheme,
    'outfit': outfit,
    'duration': duration,
    'remaining': remaining,
    'deadline': deadline?.toIso8601String(),
    'focusPaused': paused,
  };
  void save() {
    if (loadFailed || loading) {
      return;
    }
    final snapshot = jsonEncode(_json());
    _writes = _writes
        .then((_) => repository.write(snapshot))
        .then((_) {
          if (!loading && !_disposed) {
            error = null;
            notifyListeners();
          }
        })
        .catchError((Object e) {
          if (!_disposed) {
            error = 'Progress could not be saved. Please retry.';
            notifyListeners();
          }
        });
  }

  Future<String> exportSnapshot() async {
    if (loading || loadFailed) {
      throw const CloudFailure('Local progress is not ready to back up.');
    }
    await flush();
    final raw = jsonEncode(_json());
    SnapshotValidator.validate(raw);
    return raw;
  }

  Future<void> restoreSnapshot(String raw) async {
    SnapshotValidator.validate(raw);
    if (loading || loadFailed || repository is! RecoverableNovaRepository) {
      throw const CloudFailure('Local storage is not ready to restore safely.');
    }
    await flush();
    await (repository as RecoverableNovaRepository).restoreWithRecovery(raw);
    _ticker?.cancel();
    running = false;
    deadline = null;
    resting = false;
    latestReward = null;
    character.setIdle();
    await load();
    if (loadFailed) {
      throw const CloudFailure(
        'The restored data could not be loaded. Your previous progress is retained in local recovery storage.',
      );
    }
  }

  Future<void> flush() => _writes;
  void _active() {
    final today = dateKey(clock());
    if (lastActive == today) {
      return;
    }
    streak = lastActive == dateKey(clock().subtract(const Duration(days: 1)))
        ? streak + 1
        : 1;
    lastActive = today;
  }

  void greet() {
    message = 'Hey, $name! You’ve got this.';
    character.setHappy('greeting:${clock().microsecondsSinceEpoch}');
  }

  void visitUniverse() {
    if (!loading &&
        !loadFailed &&
        !resting &&
        mood != NovaMood.happy &&
        mood != NovaMood.celebrating) {
      character.react(
        'visit:${clock().microsecondsSinceEpoch}',
        NovaMood.walking,
        duration: const Duration(milliseconds: 1800),
      );
    }
  }

  void setResting(bool value) {
    if (value && running) pauseFocus();
    resting = value;
    character.setState(
      value
          ? NovaMood.sleeping
          : paused
          ? NovaMood.paused
          : NovaMood.idle,
      immediate: true,
    );
    notifyListeners();
  }

  void previewCustomization() => _discovery(NovaExpression.surprised);
  void considerAction() => _discovery(NovaExpression.thinking);
  void _discovery(NovaExpression expression) {
    if (resting ||
        running ||
        loading ||
        mood == NovaMood.celebrating ||
        mood == NovaMood.happy) {
      return;
    }
    character.react(
      'discovery:${++_discoverySequence}',
      expression == NovaExpression.thinking
          ? NovaMood.thinking
          : NovaMood.encouraging,
      expression: expression,
      duration: const Duration(milliseconds: 1400),
    );
  }

  void _reward(int amount, int previousLevel, Set<NovaAchievement> previous) {
    latestReward = NovaRewardEvent(
      sequence: ++_rewardSequence,
      xp: amount,
      level: level,
      leveledUp: level > previousLevel,
      achievements: achievements.difference(previous),
    );
  }

  void celebrate(String text, {String? eventId, bool happy = false}) {
    message = text;
    final id = eventId ?? 'focus:${clock().microsecondsSinceEpoch}:$xp';
    if (happy) {
      character.setHappy(id);
    } else {
      character.celebrate(id);
    }
  }

  void completeMission(String id) {
    rollover();
    final m = missions.firstWhere((m) => m.id == id);
    if (m.done) {
      return;
    }
    final before = level;
    final previousAchievements = achievements;
    m.done = true;
    xp += m.reward;
    _active();
    missionActivity[day] = (missionActivity[day] ?? 0) + 1;
    _reward(m.reward, before, previousAchievements);
    celebrate(
      level > before
          ? 'Level up! Welcome to level $level.'
          : completed == missions.length
          ? 'All missions complete. You are a star!'
          : '+${m.reward} XP. Look at you grow!',
      eventId: 'mission:$day:${m.id}',
      happy: level == before && completed != missions.length,
    );
    save();
    notifyListeners();
  }

  void putMission(String title, String category, {String? id}) {
    final clean = title.trim();
    if (clean.isEmpty || clean.length > 80) {
      return;
    }
    final index = missions.indexWhere((m) => m.id == id);
    if (index >= 0) {
      final old = missions[index];
      missions[index] = Mission(
        id: old.id,
        title: clean,
        category: category,
        reward: old.reward,
        done: old.done,
      );
    } else {
      missions.add(
        Mission(
          id: clock().microsecondsSinceEpoch.toString(),
          title: clean,
          category: category,
        ),
      );
    }
    save();
    notifyListeners();
  }

  void deleteMission(String id) {
    missions.removeWhere((m) => m.id == id);
    save();
    notifyListeners();
  }

  void selectDuration(int minutes) {
    if (running) {
      return;
    }
    duration = minutes;
    paused = false;
    if (!resting) character.setIdle();
    remaining = minutes * 60;
    _discovery(NovaExpression.thinking);
    save();
    notifyListeners();
  }

  void startFocus() {
    if (running) {
      return;
    }
    if (remaining <= 0) {
      remaining = duration * 60;
    }
    deadline = clock().add(Duration(seconds: remaining));
    running = true;
    paused = false;
    resting = false;
    character.setState(NovaMood.working, immediate: true);
    message = 'Your only mission: be here, now.';
    _startTicker();
    save();
    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  void tick() {
    rollover();
    if (!running || deadline == null) {
      return;
    }
    remaining = (deadline!.difference(clock()).inMilliseconds / 1000)
        .ceil()
        .clamp(0, duration * 60);
    if (remaining == 0) {
      finishFocus();
    } else {
      notifyListeners();
    }
  }

  void pauseFocus() {
    if (!running) {
      return;
    }
    tick();
    if (!running) {
      return;
    }
    running = false;
    paused = true;
    deadline = null;
    _ticker?.cancel();
    character.setState(NovaMood.paused, immediate: true);
    save();
    notifyListeners();
  }

  void resetFocus() {
    _ticker?.cancel();
    running = false;
    paused = false;
    resting = false;
    deadline = null;
    remaining = duration * 60;
    character.setState(NovaMood.idle, immediate: true);
    save();
    notifyListeners();
  }

  void finishFocus() {
    final seconds = duration * 60 - remaining;
    if (seconds < 60) {
      resetFocus();
      return;
    }
    final minutes = seconds ~/ 60;
    final reward = minutes * 2;
    final previousLevel = level;
    final previousAchievements = achievements;
    _ticker?.cancel();
    running = false;
    paused = false;
    resting = false;
    deadline = null;
    rollover();
    _active();
    xp += reward;
    activity[day] = (activity[day] ?? 0) + minutes;
    history.insert(0, {
      'date': clock().toIso8601String(),
      'minutes': minutes,
      'xp': reward,
    });
    _reward(reward, previousLevel, previousAchievements);
    remaining = duration * 60;
    character.setIdle();
    celebrate(
      'Beautiful focus. +$reward XP earned!',
      eventId: 'focus:${history.first['date']}:$xp',
    );
    save();
    notifyListeners();
  }

  void updateSettings({
    String? newName,
    int? newGoal,
    bool? motion,
    bool? newHaptics,
    bool? newSound,
    bool? newReminders,
    String? newTheme,
    String? newDisplayTheme,
    String? newOutfit,
  }) {
    if (newName != null && newName.trim().isNotEmpty) {
      name = newName.trim();
    }
    if (['dark', 'light', 'system'].contains(newDisplayTheme)) {
      displayTheme = newDisplayTheme!;
    }
    goal = newGoal ?? goal;
    animations = motion ?? animations;
    haptics = newHaptics ?? haptics;
    sound = newSound ?? sound;
    reminders = newReminders ?? reminders;
    final world = CosmicWorld.named(newTheme);
    if (world != null && level >= world.level && theme != world.name) {
      theme = world.name;
      _discovery(NovaExpression.surprised);
    }
    if (newOutfit == 'Original' ||
        (newOutfit == 'Aurora' && level >= 3) ||
        (newOutfit == 'Stardust' && level >= 5)) {
      if (outfit != newOutfit) {
        outfit = newOutfit!;
        _discovery(NovaExpression.excited);
      }
    }
    save();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    character.removeListener(_characterChanged);
    character.dispose();
    super.dispose();
  }
}
