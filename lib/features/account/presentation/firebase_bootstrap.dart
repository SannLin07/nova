import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/firebase_environment.dart';
import '../data/firebase_cloud_repository.dart';
import '../domain/cloud_account.dart';
import '../../../design_system/theme/app_theme.dart';

class FirebaseBootstrap extends StatefulWidget {
  const FirebaseBootstrap({super.key, required this.builder, this.connect});
  final Future<CloudAccountRepository?> Function()? connect;
  final Widget Function(CloudAccountRepository?) builder;
  @override
  State<FirebaseBootstrap> createState() => _FirebaseBootstrapState();
}

class _FirebaseBootstrapState extends State<FirebaseBootstrap> {
  late Future<CloudAccountRepository?> _connection = _start();
  Future<CloudAccountRepository?> _start() =>
      widget.connect?.call() ?? _connect();
  Future<CloudAccountRepository?> _connect() async {
    if (!FirebaseEnvironment.configured) {
      return null;
    }
    final app = Firebase.apps.isEmpty
        ? await Firebase.initializeApp(options: FirebaseEnvironment.options)
              .timeout(const Duration(seconds: 25))
        : Firebase.app();
    if (app.options.projectId != FirebaseEnvironment.projectId) {
      throw StateError('Firebase project mismatch');
    }
    return FirebaseCloudRepository(
      FirebaseAuth.instanceFor(app: app),
      FirebaseFirestore.instanceFor(app: app),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<CloudAccountRepository?>(
    future: _connection,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.done &&
          !snapshot.hasError) {
        return widget.builder(snapshot.data);
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(Brightness.dark),
        builder: (context, child) => Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    color: AppColors.secondary,
                    size: 42,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'NOVA',
                    style: TextStyle(fontSize: 28, letterSpacing: 6),
                  ),
                  const SizedBox(height: 24),
                  if (snapshot.hasError) ...[
                    const Text(
                      'Your cloud connection could not be started. Check the Firebase configuration or try again.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () {
                        final connection = _start();
                        setState(() {
                          _connection = connection;
                        });
                      },
                      child: const Text('Retry connection'),
                    ),
                  ] else
                    const CircularProgressIndicator(),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
