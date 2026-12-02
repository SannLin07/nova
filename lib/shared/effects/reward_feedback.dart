import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/reward_event.dart';
import '../../design_system/theme/app_theme.dart';
import '../motion/motion_tokens.dart';

/// Shows committed rewards once. Animation completion has no business callback.
class RewardFeedback extends StatefulWidget {
  const RewardFeedback({super.key, required this.event, required this.child});
  final NovaRewardEvent? event;
  final Widget child;
  @override
  State<RewardFeedback> createState() => _RewardFeedbackState();
}

class _RewardFeedbackState extends State<RewardFeedback>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _reveal = AnimationController(
    vsync: this,
    duration: MotionTokens.reveal,
  );
  NovaRewardEvent? _visible;
  Timer? _dismiss;
  bool _foreground = true;
  bool get _motion =>
      _foreground &&
      !MediaQuery.disableAnimationsOf(context) &&
      TickerMode.valuesOf(context).enabled;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    _foreground = state == null || state == AppLifecycleState.resumed;
  }

  void _hide() {
    _dismiss?.cancel();
    _reveal.stop();
    if (_visible != null) setState(() => _visible = null);
  }

  @override
  void didUpdateWidget(RewardFeedback old) {
    super.didUpdateWidget(old);
    if (widget.event?.sequence == old.event?.sequence) return;
    _dismiss?.cancel();
    _visible = _foreground ? widget.event : null;
    if (_visible == null) {
      _reveal.stop();
      return;
    }
    if (_motion) {
      _reveal.forward(from: 0);
    } else {
      _reveal.stop();
      _reveal.value = 1;
    }
    _dismiss = Timer(const Duration(seconds: 4), _hide);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_motion) {
      _reveal.stop();
      _reveal.value = 1;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) _hide();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _dismiss?.cancel();
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      widget.child,
      if (_visible case final event?)
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _reveal,
                builder: (context, _) {
                  final t = _reveal.value;
                  final opacity = !_motion
                      ? 1.0
                      : t < .1
                      ? t / .1
                      : t > .85
                      ? (1 - t) / .15
                      : 1.0;
                  return Stack(
                    children: [
                      if (_motion && event.leveledUp && t < 1)
                        Positioned.fill(
                          child: CustomPaint(painter: _RewardRings(t)),
                        ),
                      Align(
                        alignment: const Alignment(0, -.72),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Transform.translate(
                            offset: Offset(0, _motion ? -18 * t : 0),
                            child: Opacity(
                              opacity: opacity.clamp(0, 1),
                              child: Semantics(
                                liveRegion: true,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 340,
                                  ),
                                  child: Material(
                                    elevation: 8,
                                    color: NovaTheme.of(context).elevated,
                                    borderRadius: BorderRadius.circular(24),
                                    child: Container(
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(24),
                                        border: Border.all(
                                          color: event.leveledUp
                                              ? AppColors.gold
                                              : AppColors.cyan,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '+${event.xp} XP',
                                            style: const TextStyle(
                                              fontSize: 30,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.cyan,
                                            ),
                                          ),
                                          if (event.leveledUp) ...[
                                            const SizedBox(height: 6),
                                            Text(
                                              'Welcome to level ${event.level}',
                                              style: const TextStyle(
                                                color: AppColors.gold,
                                                fontSize: 18,
                                              ),
                                            ),
                                          ],
                                          for (final achievement
                                              in event.achievements) ...[
                                            const SizedBox(height: 10),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.auto_awesome_rounded,
                                                  color: AppColors.gold,
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 8),
                                                Flexible(
                                                  child: Text(
                                                    'Unlocked · ${achievement.label}',
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
    ],
  );
}

class _RewardRings extends CustomPainter {
  _RewardRings(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .25);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var ring = 0; ring < 2; ring++) {
      final phase = (t * 1.3 - ring * .14).clamp(0.0, 1.0);
      p.color = (ring == 0 ? AppColors.cyan : AppColors.gold).withValues(
        alpha: (1 - phase) * .5,
      );
      canvas.drawCircle(center, 35 + phase * 150, p);
    }
    p.style = PaintingStyle.fill;
    for (var i = 0; i < 18; i++) {
      final a = i * 2.39996;
      final d = 40 + t * (80 + i % 5 * 12);
      p.color = (i.isEven ? AppColors.gold : AppColors.cyan).withValues(
        alpha: math.pow(1 - t, 2).toDouble(),
      );
      canvas.drawCircle(
        center + Offset(math.cos(a) * d, math.sin(a) * d + 30 * t * t),
        2,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_RewardRings old) => old.t != t;
}
