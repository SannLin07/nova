import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:nova/core/nova_store.dart';

final class MemoryRepository implements NovaRepository {
  String? value;
  bool fail = false;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String value) async {
    if (fail) {
      throw const FileSystemException('Unavailable');
    }
    this.value = value;
  }
}

void main() {
  late MemoryRepository repo;
  late NovaStore s;
  late DateTime now;
  setUp(() async {
    now = DateTime(2026, 11, 11, 10);
    repo = MemoryRepository();
    s = NovaStore(repo, clock: () => now);
    await s.load();
  });
  tearDown(() async {
    await s.flush();
    s.dispose();
  });
  test('missions award once and progress survives a new store', () async {
    s.completeMission('learn');
    s.completeMission('learn');
    await s.flush();
    expect(s.xp, 60);
    expect(s.completed, 1);
    expect(s.streak, 1);
    final restored = NovaStore(repo, clock: () => now);
    await restored.load();
    expect(restored.xp, 60);
    expect(restored.completed, 1);
    restored.dispose();
  });
  test('custom missions can be edited and deleted without awarding XP', () {
    s.putMission('Write a chapter', 'Creative');
    final id = s.missions.last.id;
    s.putMission('Write two pages', 'Creative', id: id);
    expect(s.missions.last.title, 'Write two pages');
    s.deleteMission(id);
    expect(s.missions.length, 5);
    expect(s.xp, 0);
  });
  test(
    'focus uses elapsed time, pause preserves it, finish cannot award twice',
    () {
      s.selectDuration(15);
      s.startFocus();
      now = now.add(const Duration(seconds: 90));
      s.tick();
      expect(s.remaining, 810);
      s.pauseFocus();
      now = now.add(const Duration(hours: 1));
      s.tick();
      expect(s.remaining, 810);
      s.startFocus();
      now = now.add(const Duration(seconds: 90));
      s.tick();
      s.finishFocus();
      expect(s.todayMinutes, 3);
      expect(s.xp, 6);
      s.finishFocus();
      expect(s.xp, 6);
      expect(s.history.length, 1);
    },
  );
  test('expired persisted focus completes once on resume', () async {
    s.selectDuration(15);
    s.startFocus();
    await s.flush();
    s.dispose();
    now = now.add(const Duration(minutes: 20));
    s = NovaStore(repo, clock: () => now);
    await s.load();
    await s.flush();
    expect(s.history.length, 1);
    expect(s.xp, 30);
    expect(s.running, false);
    final restored = NovaStore(repo, clock: () => now);
    await restored.load();
    expect(restored.history.length, 1);
    restored.dispose();
  });
  test('new day resets checks, advances streak, and preserves lifetime XP', () {
    s.completeMission('learn');
    now = now.add(const Duration(days: 1));
    s.rollover();
    expect(s.completed, 0);
    s.completeMission('read');
    expect(s.streak, 2);
    expect(s.xp, 100);
  });
  test('save failure retains state and retry persists it', () async {
    repo.fail = true;
    s.completeMission('learn');
    await s.flush();
    expect(s.error, isNotNull);
    expect(s.xp, 60);
    repo.fail = false;
    s.save();
    await s.flush();
    expect(s.error, isNull);
    expect(repo.value, contains('60'));
  });
  test('corrupt data is never overwritten by retry or settings', () async {
    repo.value = '{invalid';
    await s.load();
    expect(s.loadFailed, true);
    s.save();
    await s.flush();
    expect(repo.value, '{invalid');
  });
  test('level and customization round trip', () async {
    for (final m in s.missions.toList()) {
      s.completeMission(m.id);
    }
    expect(s.xp, 240);
    s.updateSettings(newName: 'Sky', newGoal: 60, motion: false);
    await s.flush();
    final restored = NovaStore(repo, clock: () => now);
    await restored.load();
    expect(restored.name, 'Sky');
    expect(restored.goal, 60);
    expect(restored.animations, false);
    restored.dispose();
  });
  test('real Hive box writes and reloads a versioned snapshot', () async {
    final dir = await Directory.systemTemp.createTemp('nova_test');
    Hive.init(dir.path);
    final box = await Hive.openBox<String>('test');
    final disk = HiveNovaRepository(box: box);
    final first = NovaStore(disk, clock: () => now);
    await first.load();
    first.completeMission('read');
    await first.flush();
    first.dispose();
    await box.close();
    final reopened = await Hive.openBox<String>('test');
    final second = NovaStore(
      HiveNovaRepository(box: reopened),
      clock: () => now,
    );
    await second.load();
    expect(second.xp, 40);
    expect(second.completed, 1);
    second.dispose();
    await reopened.close();
    await dir.delete(recursive: true);
  });
}
