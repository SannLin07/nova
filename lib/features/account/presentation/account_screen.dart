import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/nova_store.dart';

import '../../../shared/components.dart';
import 'cloud_account_controller.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _register = false, _visible = false;
  String? _localError;
  bool _restoring = false;
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<bool> _confirm(String title, String body) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Continue'),
            ),
          ],
        ),
      ) ??
      false;
  Future<void> _save(CloudAccountController c) async {
    final s = context.read<NovaStore>();
    setState(() => _localError = null);
    if (c.backup != null &&
        !await _confirm(
          'Replace cloud backup?',
          'This saves the progress from this device over your existing cloud backup.',
        )) {
      return;
    }
    if (!mounted) {
      return;
    }
    try {
      final raw = await s.exportSnapshot();
      if (!mounted) {
        return;
      }
      await c.saveBackup(raw);
    } on CloudFailure catch (e) {
      if (mounted) {
        setState(() => _localError = e.message);
      }
    }
  }

  Future<void> _restore(CloudAccountController c) async {
    final s = context.read<NovaStore>();
    final backup = c.backup;
    final uid = c.identity?.id;
    if (backup == null ||
        !await _confirm(
          'Restore cloud backup?',
          'This replaces this device’s current progress. A recovery copy of the current progress will be kept on this device.',
        )) {
      return;
    }
    if (!mounted || c.identity?.id != uid) {
      return;
    }
    setState(() {
      _restoring = true;
      _localError = null;
    });
    try {
      await s.restoreSnapshot(backup.payload);
      if (mounted) {
        c.showNotice('Your cloud backup was restored on this device.');
      }
    } on CloudFailure catch (e) {
      if (mounted) {
        setState(() => _localError = e.message);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _localError = 'Restore failed. Your progress is retained in local recovery storage.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _restoring = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CloudAccountController>();
    final busy = c.busy || _restoring;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageHeading(
          'A home among the stars',
          'Your Nova account',
          'Keep a private cloud backup of your personal universe.',
        ),
        if (!c.configured)
          const EnergyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cloud_off_outlined, color: purple),
                SizedBox(height: 16),
                Text('Firebase connection is being configured.'),
                SizedBox(height: 10),
                Text(
                  'Your local universe is available. Cloud sign-in will become available when this build is connected to your Firebase project.',
                ),
              ],
            ),
          )
        else if (c.identity == null)
          EnergyCard(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _register
                        ? 'Start your cloud journey'
                        : 'Welcome back, Explorer',
                    style: AppTypography.title,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _email,
                    enabled: !busy,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: 'Email address',
                    ),
                    validator: (value) =>
                        value != null &&
                            RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                .hasMatch(value.trim())
                        ? null
                        : 'Enter a valid email address.',
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _password,
                    enabled: !busy,
                    obscureText: !_visible,
                    autofillHints: [
                      _register
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    decoration: InputDecoration(
                      labelText: 'Password',
                      suffixIcon: IconButton(
                        tooltip: _visible ? 'Hide password' : 'Show password',
                        onPressed: () => setState(() => _visible = !_visible),
                        icon: Icon(
                          _visible ? Icons.visibility_off : Icons.visibility,
                        ),
                      ),
                    ),
                    validator: (v) => v == null || v.isEmpty
                        ? 'Enter your password.'
                        : _register && v.length < 8
                        ? 'Use at least 8 characters.'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    _register ? 'Create account' : 'Sign in',
                    icon: Icons.arrow_forward,
                    onPressed: busy
                        ? null
                        : () async {
                            if (!_form.currentState!.validate()) {
                              return;
                            }
                            setState(() => _localError = null);
                            await c.authenticate(
                              _email.text,
                              _password.text,
                              register: _register,
                            );
                            if (mounted && c.identity != null) {
                              _password.clear();
                            }
                          },
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => setState(() => _register = !_register),
                    child: Text(
                      _register
                          ? 'Already have an account? Sign in'
                          : 'New here? Create an account',
                    ),
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () {
                            if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                .hasMatch(_email.text.trim())) {
                              setState(
                                () => _localError =
                                    'Enter your email address above first.',
                              );
                              return;
                            }
                            setState(() => _localError = null);
                            c.resetPassword(_email.text);
                          },
                    child: const Text('Forgot password?'),
                  ),
                ],
              ),
            ),
          )
        else ...[
          EnergyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.cloud_done_outlined, color: cyan),
                const SizedBox(height: 16),
                Text(c.identity!.email, style: AppTypography.title),
                const SizedBox(height: 12),
                Text(
                  c.identity!.verified
                      ? 'Email verified'
                      : 'Verify your email before using cloud backup.',
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: [
                    if (!c.identity!.verified)
                      TextButton(
                        onPressed: busy ? null : c.verifyEmail,
                        child: const Text('Send verification email'),
                      ),
                    TextButton(
                      onPressed: busy ? null : c.refreshIdentity,
                      child: const Text('Refresh account'),
                    ),
                    TextButton(
                      onPressed: busy ? null : c.signOut,
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          EnergyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your private cloud backup',
                  style: AppTypography.title,
                ),
                const SizedBox(height: 12),
                Text(
                  !c.backupLoaded
                      ? 'Refresh to check for an existing backup.'
                      : c.backup == null
                      ? 'No cloud backup yet. Save this device’s universe to begin.'
                      : 'Backup revision ${c.backup!.revision}${c.backup!.updatedAt == null ? '' : ' · ${c.backup!.updatedAt!.toLocal().toString().substring(0, 16)}'}',
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: busy || !c.identity!.verified
                          ? null
                          : c.refreshBackup,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh backup'),
                    ),
                    FilledButton.icon(
                      onPressed:
                          busy || !c.identity!.verified || !c.backupLoaded
                          ? null
                          : () => _save(c),
                      icon: const Icon(Icons.cloud_upload_outlined),
                      label: const Text('Back up this device'),
                    ),
                    OutlinedButton.icon(
                      onPressed: busy || c.backup == null
                          ? null
                          : () => _restore(c),
                      icon: const Icon(Icons.cloud_download_outlined),
                      label: const Text('Restore backup'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Backups are saved only when you choose. Local progress remains on this device when you sign out. XP in a backup is personal progress, not a verified server reward balance.',
                  style: TextStyle(
                    color: NovaTheme.of(context).muted,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (busy)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_localError ?? c.error case final String error)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(error, style: const TextStyle(color: AppColors.error)),
          ),
        if (c.notice case final String notice)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(notice, style: const TextStyle(color: cyan)),
          ),
      ],
    );
  }
}
