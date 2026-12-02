import 'package:nova/features/account/presentation/firebase_bootstrap.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:nova/core/nova_store.dart';
import 'package:nova/features/account/domain/snapshot_validator.dart';
import 'package:nova/features/account/presentation/cloud_account_controller.dart';
import 'package:nova/main.dart';

import 'store_test.dart' show MemoryRepository;

final class FakeCloud implements CloudAccountRepository {
  final events = StreamController<CloudIdentity?>.broadcast();
  CloudBackup? saved;
  bool fail = false;
  int writes = 0;
  Completer<CloudBackup>? pending;
  @override
  Stream<CloudIdentity?> get identities => events.stream;
  @override
  Future<CloudIdentity> signIn(String email, String password) async =>
      CloudIdentity(id: 'alice', email: email, verified: true);
  @override
  Future<CloudIdentity> register(String email, String password) =>
      signIn(email, password);
  @override
  Future<void> signOut() async {
    events.add(null);
  }

  @override
  Future<CloudIdentity?> refreshIdentity() async => const CloudIdentity(
    id: 'alice',
    email: 'alice@example.test',
    verified: true,
  );
  @override
  Future<void> sendVerification() async {}
  @override
  Future<void> resetPassword(String email) async {}
  @override
  Future<CloudBackup?> readBackup() async {
    if (fail) {
      throw const CloudFailure('Offline');
    }
    return saved;
  }

  @override
  Future<CloudBackup> writeBackup(
    String payload, {
    required int expectedRevision,
  }) async {
    writes++;
    if (fail) {
      throw const CloudFailure('Offline');
    }
    if (pending != null) {
      return pending!.future;
    }
    if (expectedRevision != (saved?.revision ?? 0)) {
      throw const CloudFailure('A newer backup exists.');
    }
    return saved = CloudBackup(
      payload: payload,
      revision: expectedRevision + 1,
    );
  }
}

void main() {
  late String snapshot;
  setUp(() async {
    final s = NovaStore(MemoryRepository());
    await s.load();
    snapshot = await s.exportSnapshot();
    s.dispose();
  });
  test(
    'snapshot validation accepts legacy data and rejects malformed state',
    () {
      expect(() => SnapshotValidator.validate(snapshot), returnsNormally);
      for (final raw in [
        '{bad',
        jsonEncode({'version': 2}),
        snapshot.replaceFirst('"goal":45', '"goal":0'),
      ]) {
        expect(
          () => SnapshotValidator.validate(raw),
          throwsA(isA<CloudFailure>()),
        );
      }
    },
  );
  test('saving requires a server refresh and preserves errors without fake success', () async {
    final repo = FakeCloud();
    final c = CloudAccountController(repo);
    await c.authenticate('alice@example.test', 'test-password');
    expect(c.identity?.id, 'alice');
    expect(await c.saveBackup(snapshot), false);
    expect(repo.writes, 0);
    expect(await c.refreshBackup(), true);
    expect(await c.saveBackup(snapshot), true);
    expect(c.backup?.revision, 1);
    repo.fail = true;
    expect(await c.saveBackup(snapshot), false);
    expect(c.backup?.revision, 1);
    expect(c.notice, isNull);
    expect(c.error, 'Offline');
    c.dispose();
    await repo.events.close();
  });
  test(
    'a newer remote revision cannot be overwritten with stale data',
    () async {
      final repo = FakeCloud();
      final c = CloudAccountController(repo);
      await c.authenticate('alice@example.test', 'password');
      await c.refreshBackup();
      repo.saved = CloudBackup(payload: snapshot, revision: 1);
      expect(await c.saveBackup(snapshot), false);
      expect(c.error, contains('newer'));
      c.dispose();
      await repo.events.close();
    },
  );
  test(
    'changing account during an upload discards the previous account result',
    () async {
      final repo = FakeCloud();
      final c = CloudAccountController(repo);
      await c.authenticate('alice@example.test', 'password');
      await c.refreshBackup();
      repo.pending = Completer();
      final action = c.saveBackup(snapshot);
      await Future<void>.delayed(Duration.zero);
      repo.events.add(
        const CloudIdentity(
          id: 'bob',
          email: 'bob@example.test',
          verified: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      repo.pending!.complete(CloudBackup(payload: snapshot, revision: 1));
      expect(await action, false);
      expect(c.backup, isNull);
      expect(c.identity?.id, 'bob');
      c.dispose();
      await repo.events.close();
    },
  );
  test(
    'restore retains a real Hive recovery copy and rejects invalid input first',
    () async {
      final dir = await Directory.systemTemp.createTemp('nova_cloud_restore');
      Hive.init(dir.path);
      final box = await Hive.openBox<String>('restore');
      final repo = HiveNovaRepository(box: box);
      final store = NovaStore(repo);
      await store.load();
      store.completeMission('learn');
      await store.flush();
      final before = await repo.read();
      expect(
        () => store.restoreSnapshot('{invalid'),
        throwsA(isA<CloudFailure>()),
      );
      await Future<void>.delayed(Duration.zero);
      expect(await repo.read(), before);
      await store.restoreSnapshot(snapshot);
      expect(store.xp, 0);
      expect(box.get('recovery-before-restore'), before);
      await store.flush();
      store.dispose();
      await box.close();
      await dir.delete(recursive: true);
    },
  );
  testWidgets(
    'cloud bootstrap leaves navigation untouched while initializing',
    (tester) async {
      final connection = Completer<CloudAccountRepository?>();
      await tester.pumpWidget(
        FirebaseBootstrap(
          connect: () => connection.future,
          builder: (_) => const MaterialApp(home: Text('Connected app')),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(Navigator), findsNothing);
      connection.complete(null);
      await tester.pump();
      await tester.pump();
      expect(find.text('Connected app'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('failed Firebase startup offers a working retry', (tester) async {
    var attempt = 0;
    await tester.pumpWidget(
      FirebaseBootstrap(
        connect: () async {
          if (attempt++ == 0) {
            throw const CloudFailure('Connection failed');
          }
          return null;
        },
        builder: (_) => const MaterialApp(home: Text('Connected app')),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Retry connection'), findsOneWidget);
    await tester.tap(find.text('Retry connection'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Connected app'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'account form validates registration and connects backup controls',
    (tester) async {
      final cloud = FakeCloud();
      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump();
      }

      await tester.pumpWidget(
        NovaApp(repository: MemoryRepository(), cloudRepository: cloud),
      );
      await settle();
      await tester.tap(find.byTooltip('Profile and settings'));
      await settle();
      await tester.ensureVisible(find.text('Manage account'));
      await tester.tap(find.text('Manage account'));
      await settle();
      await tester.ensureVisible(find.text('New here? Create an account'));
      await tester.tap(find.text('New here? Create an account'));
      await settle();
      await tester.enterText(find.byType(TextFormField).first, 'bad-email');
      await tester.enterText(find.byType(TextFormField).last, 'short');
      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await settle();
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.text('Use at least 8 characters.'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).first,
        'alice@example.test',
      );
      await tester.enterText(
        find.byType(TextFormField).last,
        'valid-test-password',
      );
      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await settle();
      expect(find.text('alice@example.test'), findsOneWidget);
      await tester.ensureVisible(find.text('Refresh backup'));
      await tester.tap(find.text('Refresh backup'));
      await settle();
      await tester.ensureVisible(find.text('Back up this device'));
      await tester.tap(find.text('Back up this device'));
      await settle();
      expect(cloud.saved?.revision, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      await cloud.events.close();
    },
  );
  testWidgets(
    'unconfigured Firebase is explicit and does not fake authentication',
    (tester) async {
      await tester.pumpWidget(NovaApp(repository: MemoryRepository()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byTooltip('Profile and settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.ensureVisible(find.text('Manage account'));
      await tester.tap(find.text('Manage account'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.text('Firebase connection is being configured.'),
        findsOneWidget,
      );
      expect(find.text('Sign in'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    },
  );
}
