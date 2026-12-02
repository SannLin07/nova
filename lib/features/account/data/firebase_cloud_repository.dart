import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/cloud_account.dart';
import '../domain/snapshot_validator.dart';

final class FirebaseCloudRepository implements CloudAccountRepository {
  FirebaseCloudRepository(this.auth, this.database);
  final FirebaseAuth auth;
  final FirebaseFirestore database;
  CloudIdentity _identity(User user) => CloudIdentity(
    id: user.uid,
    email: user.email ?? '',
    verified: user.emailVerified,
  );
  @override
  Stream<CloudIdentity?> get identities =>
      auth.userChanges().map((u) => u == null ? null : _identity(u));
  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(const Duration(seconds: 25));
    } on CloudFailure {
      rethrow;
    } on TimeoutException {
      throw const CloudFailure(
        'The connection took too long. Check your internet and retry.',
      );
    } on FirebaseException catch (e) {
      throw CloudFailure(switch (e.code) {
        'invalid-email' => 'Enter a valid email address.',
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'The email or password could not be verified.',
        'email-already-in-use' =>
          'This email is already registered. Try signing in.',
        'weak-password' =>
          'Choose a stronger password with at least 8 characters.',
        'too-many-requests' =>
          'Too many attempts. Please wait before trying again.',
        'operation-not-allowed' =>
          'Email sign-in is not enabled for this Firebase project yet.',
        'permission-denied' => 'Cloud access was denied. Verify your email and the project’s database rules.',
        'unavailable' || 'network-request-failed' =>
          'The cloud is unavailable. Your local progress is safe.',
        'failed-precondition' =>
          'The database is not ready. Check its setup and try again.',
        _ => 'The cloud request could not be completed. Please retry.',
      });
    }
  }

  String _uid() {
    final user = auth.currentUser;
    if (user == null) {
      throw const CloudFailure('Sign in to access your cloud backup.');
    }
    return user.uid;
  }

  void _sameUser(String uid) {
    if (auth.currentUser?.uid != uid) {
      throw const CloudFailure('Your account changed. Please try again.');
    }
  }

  @override
  Future<CloudIdentity> signIn(String email, String password) => _run(
    () async => _identity(
      (await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      )).user!,
    ),
  );
  @override
  Future<CloudIdentity> register(String email, String password) =>
      _run(() async {
        final user = (await auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        )).user!;
        return _identity(user);
      });
  @override
  Future<void> resetPassword(String email) => _run(() async {
    try {
      await auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code != 'user-not-found') {
        rethrow;
      }
    }
  });
  @override
  Future<void> sendVerification() => _run(() async {
    final u = auth.currentUser;
    if (u == null) {
      throw const CloudFailure('Sign in first.');
    }
    await u.sendEmailVerification();
  });
  @override
  Future<CloudIdentity?> refreshIdentity() => _run(() async {
    await auth.currentUser?.reload();
    await auth.currentUser?.getIdToken(true);
    final user = auth.currentUser;
    return user == null ? null : _identity(user);
  });
  @override
  Future<void> signOut() => _run(auth.signOut);
  @override
  Future<CloudBackup?> readBackup() => _run(() async {
    final uid = _uid();
    final doc = await database
        .doc('users/$uid/backups/main')
        .get(const GetOptions(source: Source.server));
    _sameUser(uid);
    final data = doc.data();
    if (data == null) {
      return null;
    }
    final raw = data['payload'] as String;
    SnapshotValidator.validate(raw);
    return CloudBackup(
      payload: raw,
      revision: data['revision'] as int,
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  });
  @override
  Future<CloudBackup> writeBackup(
    String payload, {
    required int expectedRevision,
  }) => _run(() async {
    SnapshotValidator.validate(payload);
    final uid = _uid();
    final ref = database.doc('users/$uid/backups/main');
    await database.runTransaction((tx) async {
      _sameUser(uid);
      final existing = await tx.get(ref);
      final revision = existing.data()?['revision'] as int? ?? 0;
      if (revision != expectedRevision) {
        throw const CloudFailure(
          'A newer backup exists. Refresh it before saving again.',
        );
      }
      tx.set(ref, {
        'schemaVersion': 1,
        'payload': payload,
        'revision': revision + 1,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    _sameUser(uid);
    return CloudBackup(
      payload: payload,
      revision: expectedRevision + 1,
      updatedAt: DateTime.now(),
    );
  });
}
