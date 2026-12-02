import 'features/account/presentation/account_screen.dart';
import 'features/account/presentation/firebase_bootstrap.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'features/account/presentation/cloud_account_controller.dart';

import 'core/nova_store.dart';
import 'core/cosmic_world.dart';
import 'features/home/home_screen.dart';
import 'features/missions/missions_screen.dart';
import 'features/focus/focus_screen.dart';
import 'features/progress/progress_screen.dart';
import 'features/universe/universe_screen.dart';
import 'features/settings/settings_screen.dart';
import 'shared/components.dart';
import 'shared/effects/reward_feedback.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final local = HiveNovaRepository();
  runApp(
    FirebaseBootstrap(
      builder: (cloud) => NovaApp(repository: local, cloudRepository: cloud),
    ),
  );
}

class NovaApp extends StatefulWidget {
  const NovaApp({super.key, required this.repository, this.cloudRepository});
  final CloudAccountRepository? cloudRepository;
  final NovaRepository repository;
  @override
  State<NovaApp> createState() => _NovaAppState();
}

class _NovaAppState extends State<NovaApp> {
  late final CloudAccountController cloudAccount = CloudAccountController(
    widget.cloudRepository,
  );
  late final NovaStore store = NovaStore(widget.repository)..load();
  late final GoRouter router = GoRouter(
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            _Shell(path: state.uri.path, child: child),
        routes: [
          for (final route in [
            ('/', const HomeScreen()),
            ('/missions', const MissionsScreen()),
            ('/focus', const FocusScreen()),
            ('/progress', const ProgressScreen()),
            ('/universe', const UniverseScreen()),
            ('/settings', const SettingsScreen()),
            ('/account', const AccountScreen()),
          ])
            GoRoute(path: route.$1, builder: (_, _) => route.$2),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('A little off orbit.'),
            TextButton(
              onPressed: () => context.go('/'),
              child: const Text('Return home'),
            ),
          ],
        ),
      ),
    ),
  );
  @override
  void dispose() {
    router.dispose();
    store.dispose();
    cloudAccount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: store),
      ChangeNotifierProvider.value(value: cloudAccount),
    ],
    child: Consumer<NovaStore>(
      builder: (context, s, child) => MaterialApp.router(
        title: 'NOVA — Your Personal Universe',
        debugShowCheckedModeBanner: false,
        routerConfig: router,
        theme: AppTheme.build(
          Brightness.light,
          accent: Color(
            (CosmicWorld.named(s.theme) ?? CosmicWorld.all.first).color,
          ),
          sky: Color((CosmicWorld.named(s.theme) ?? CosmicWorld.all.first).sky),
        ),
        darkTheme: AppTheme.build(
          Brightness.dark,
          accent: Color(
            (CosmicWorld.named(s.theme) ?? CosmicWorld.all.first).color,
          ),
          sky: Color((CosmicWorld.named(s.theme) ?? CosmicWorld.all.first).sky),
        ),
        themeMode: ThemeMode.values.byName(s.displayTheme),
        themeAnimationDuration: s.animations
            ? const Duration(milliseconds: 350)
            : Duration.zero,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations:
                MediaQuery.disableAnimationsOf(context) || !s.animations,
          ),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    ),
  );
}

const _destinations = [
  ('Home', '/', Icons.grid_view_rounded),
  ('Missions', '/missions', Icons.check_circle_outline_rounded),
  ('Focus', '/focus', Icons.timelapse_rounded),
  ('Progress', '/progress', Icons.bar_chart_rounded),
  ('Universe', '/universe', Icons.public_rounded),
];

class _Shell extends StatefulWidget {
  const _Shell({required this.path, required this.child});
  final String path;
  final Widget child;
  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final s = context.read<NovaStore>();
      s.tick();
      s.rollover();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<NovaStore>();
    final desktop = MediaQuery.sizeOf(context).width >= 850;
    if (s.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: purple)),
      );
    }
    if (s.loadFailed) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, color: purple, size: 45),
                const SizedBox(height: 20),
                Text(s.error!, textAlign: TextAlign.center),
                const SizedBox(height: 20),
                PrimaryButton('Retry', onPressed: s.load),
              ],
            ),
          ),
        ),
      );
    }
    final content = Column(
      children: [
        Container(
          height: 76,
          padding: EdgeInsets.symmetric(horizontal: desktop ? 36 : 20),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: NovaTheme.of(context).border),
            ),
          ),
          child: Row(
            children: [
              if (!desktop) ...[
                const Icon(Icons.auto_awesome, color: purple, size: 22),
                const SizedBox(width: 9),
                const Text(
                  'NOVA',
                  style: TextStyle(
                    letterSpacing: 5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
              ] else ...[
                Text(
                  widget.path == '/'
                      ? 'Your personal universe'
                      : widget.path.substring(1).toUpperCase(),
                  style: TextStyle(
                    color: NovaTheme.of(context).muted,
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.circle, color: cyan, size: 5),
                const SizedBox(width: 8),
                Text(
                  'A little better, every day',
                  style: TextStyle(
                    color: NovaTheme.of(context).muted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(width: 24),
              ],
              IconButton(
                tooltip: 'Nova encouragement',
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('A note from Nova'),
                    content: Text(
                      s.completed == s.missions.length && s.missions.isNotEmpty
                          ? 'You completed every mission today. Take a moment to enjoy it.'
                          : 'You have ${s.missions.length - s.completed} little adventures waiting. Your next small step is enough.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Thanks, Nova'),
                      ),
                    ],
                  ),
                ),
                icon: Icon(
                  Icons.notifications_none_rounded,
                  color: NovaTheme.of(context).muted,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                tooltip: 'Profile and settings',
                onPressed: () => context.go('/settings'),
                style: IconButton.styleFrom(
                  backgroundColor: NovaTheme.of(context).elevated,
                ),
                icon: Text(
                  s.name.isEmpty ? 'E' : s.name[0].toUpperCase(),
                  style: TextStyle(
                    color: NovaTheme.of(context).text,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (s.error != null)
          MaterialBanner(
            content: Text(s.error!),
            actions: [
              TextButton(onPressed: s.save, child: const Text('Retry save')),
            ],
          ),
        Expanded(
          child: ClipRect(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(widget.path),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              tween: Tween(
                begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.0,
                end: 1,
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(desktop ? 36 : 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1150),
                    child: widget.child,
                  ),
                ),
              ),
              builder: (_, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 12 * (1 - value)),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ],
    );
    return Scaffold(
      body: RewardFeedback(
        event: s.latestReward,
        child: CosmicBackground(
          theme: s.theme,
          quiet: s.running,
          child: SafeArea(
            child: Row(
              children: [
                if (desktop) _Sidebar(path: widget.path),
                Expanded(child: content),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: desktop
          ? null
          : NavigationBar(
              height: 72,
              backgroundColor: NovaTheme.of(context).surface,
              selectedIndex: _destinations
                  .indexWhere((d) => d.$2 == widget.path)
                  .clamp(0, 4),
              onDestinationSelected: (i) => context.go(_destinations[i].$2),
              destinations: [
                for (final d in _destinations)
                  NavigationDestination(
                    icon: Icon(d.$3, size: 22),
                    label: d.$1,
                  ),
              ],
            ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.path});
  final String path;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<NovaStore>();
    return Container(
      width: 210,
      decoration: BoxDecoration(
        color: NovaTheme.of(context).background.withValues(alpha: .9),
        border: Border(right: BorderSide(color: NovaTheme.of(context).border)),
      ),
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 22),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.auto_awesome, color: purple, size: 28),
                SizedBox(width: 12),
                Text(
                  'NOVA',
                  style: TextStyle(
                    fontSize: 25,
                    letterSpacing: 6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(left: 41, top: 6),
              child: Text(
                'YOUR PERSONAL UNIVERSE',
                style: TextStyle(
                  color: NovaTheme.of(context).muted,
                  fontSize: 7,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 60),
            Text(
              'YOUR SPACE',
              style: TextStyle(
                color: NovaTheme.of(context).muted,
                fontSize: 9,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 20),
            for (final d in _destinations)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  selected: path == d.$2,
                  selectedTileColor: Theme.of(context).colorScheme.primary
                      .withValues(alpha: .14),
                  selectedColor: NovaTheme.of(context).text,
                  leading: Icon(
                    d.$3,
                    size: 20,
                    color: path == d.$2
                        ? Theme.of(context).colorScheme.primary
                        : NovaTheme.of(context).muted,
                  ),
                  title: Text(
                    d.$1,
                    style: TextStyle(
                      fontSize: 13,
                      color: path == d.$2
                          ? NovaTheme.of(context).text
                          : NovaTheme.of(context).muted,
                    ),
                  ),
                  onTap: () => context.go(d.$2),
                ),
              ),
            const Spacer(),
            if (s.reminders)
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: NovaTheme.of(context).elevated,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.auto_awesome_outlined,
                      color: AppColors.gold,
                      size: 19,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'You’re made of\npossibility.',
                      style: TextStyle(fontSize: 15, height: 1.5),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Let’s discover a little more.',
                      style: TextStyle(
                        color: NovaTheme.of(context).muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 22),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              leading: Icon(
                Icons.settings_outlined,
                color: NovaTheme.of(context).muted,
                size: 20,
              ),
              title: Text(
                'Settings',
                style: TextStyle(
                  color: NovaTheme.of(context).muted,
                  fontSize: 12,
                ),
              ),
              onTap: () => context.go('/settings'),
            ),
            const SizedBox(height: 10),
            Text(
              '✧  A LITTLE PROGRESS, EVERY DAY',
              style: TextStyle(
                color: NovaTheme.of(context).muted,
                fontSize: 7,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
