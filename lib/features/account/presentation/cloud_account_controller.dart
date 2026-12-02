import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/cloud_account.dart';
import '../domain/snapshot_validator.dart';
export '../domain/cloud_account.dart';

final class CloudAccountController extends ChangeNotifier {
  CloudAccountController(this.repository) {
    _subscription = repository?.identities.listen(
      (u) {
        if (_disposed) {
          return;
        }
        if (identity?.id != u?.id) {
          backup = null;
          backupLoaded = false;
          _generation++;
        }
        identity = u;
        notifyListeners();
      },
      onError: (_) {
        error = 'Your cloud session could not be restored. Sign in again.';
        if (!_disposed) {
          notifyListeners();
        }
      },
    );
  }
  final CloudAccountRepository? repository;
  StreamSubscription<CloudIdentity?>? _subscription;
  CloudIdentity? identity;
  CloudBackup? backup;
  bool backupLoaded = false;
  bool busy = false;
  bool _disposed = false;
  int _generation = 0;
  String? error, notice;
  bool get configured => repository != null;
  Future<bool> _run(
    Future<void> Function() action, {
    bool allowIdentityChange = false,
  }) async {
    if (busy) {
      return false;
    }
    busy = true;
    error = null;
    notice = null;
    final generation = _generation;
    notifyListeners();
    try {
      await action();
      if (!allowIdentityChange && generation != _generation) {
        return false;
      }
      return true;
    } on CloudFailure catch (e) {
      if (!_disposed) {
        error = e.message;
      }
      return false;
    } catch (_) {
      if (!_disposed) {
        error = 'This request could not be completed. Please retry.';
      }
      return false;
    } finally {
      busy = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<bool> authenticate(
    String email,
    String password, {
    bool register = false,
  }) => _run(() async {
    if (repository == null) {
      throw const CloudFailure(
        'Firebase is not configured for this build yet.',
      );
    }
    identity = register
        ? await repository!.register(email, password)
        : await repository!.signIn(email, password);
    backup = null;
    backupLoaded = false;
    _generation++;
    if (register) {
      notice = 'Account created. You can send a verification email below.';
    }
  }, allowIdentityChange: true);
  Future<bool> resetPassword(String email) => _run(() async {
    if (repository == null) {
      throw const CloudFailure('Firebase is not configured.');
    }
    await repository!.resetPassword(email);
    notice =
        'If this address has an account, a password reset email has been sent.';
  });
  Future<bool> verifyEmail() => _run(() async {
    await repository!.sendVerification();
    notice = 'Verification email sent. Check your inbox.';
  });
  Future<bool> signOut() => _run(() async {
    await repository!.signOut();
    identity = null;
    backup = null;
    backupLoaded = false;
    _generation++;
  }, allowIdentityChange: true);
  Future<bool> refreshIdentity() => _run(() async {
    identity = await repository!.refreshIdentity();
  }, allowIdentityChange: true);
  Future<bool> refreshBackup() => _run(() async {
    final generation = _generation;
    final found = await repository!.readBackup();
    if (generation != _generation || _disposed) {
      return;
    }
    backup = found;
    backupLoaded = true;
  });
  Future<bool> saveBackup(String raw) => _run(() async {
    if (!backupLoaded) {
      throw const CloudFailure('Refresh the cloud backup before saving.');
    }
    SnapshotValidator.validate(raw);
    final generation = _generation;
    final saved = await repository!.writeBackup(
      raw,
      expectedRevision: backup?.revision ?? 0,
    );
    if (generation != _generation || _disposed) {
      return;
    }
    backup = saved;
    notice = 'Your backup was saved to Firestore.';
  });
  void showNotice(String value) {
    notice = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _subscription?.cancel();
    super.dispose();
  }
}
