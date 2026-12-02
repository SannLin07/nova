import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../data/nova_rig_assets.dart';
import '../../domain/character_state.dart';
import '../../domain/nova_motion.dart';
import 'nova_rig_painter.dart';
import '../../../../shared/motion/motion_tokens.dart';

class NovaCharacter extends StatefulWidget {
  const NovaCharacter({
    super.key,
    this.mood = NovaMood.idle,
    this.expression,
    this.eventId,
    this.animate = true,
    this.outfit = 'Original',
    this.size = 300,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.floating = true,
    this.energy = 1,
    this.amplitude = 5,
    this.reducedMotion = false,
    this.onTap,
  });
  final NovaMood mood;
  final NovaExpression? expression;
  final String? eventId;
  final bool animate, floating, reducedMotion;
  final String outfit;
  final double size, energy, amplitude;
  final double? width, height;
  final BoxFit fit;
  final VoidCallback? onTap;
  @override
  State<NovaCharacter> createState() => _NovaCharacterState();
}

class _NovaCharacterState extends State<NovaCharacter>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const _spring = SpringDescription(
    mass: 1,
    stiffness: 190,
    damping: 23,
  );
  bool _foreground = true, _loadFailed = false, _started = false;
  NovaRigAssets? _assets;
  Offset _gaze = Offset.zero, _gazeTarget = Offset.zero;
  int _idleLoops = 0;
  double _lastCycle = 0;
  late NovaMood _targetMood = widget.mood;
  late NovaExpression? _targetFaceOverride = widget.expression;
  late NovaExpression _targetExpression =
      widget.expression ?? NovaFacePose.expressionForMood(widget.mood);
  late NovaRigPose _fromPose = NovaRigPose.forMood(widget.mood, 0);
  late NovaFacePose _fromFace = NovaFacePose.forMood(
    widget.mood,
    widget.expression,
  );
  late Color _fromSuit = _suit(widget.outfit);
  late double _fromTint = widget.outfit == 'Original' ? 0 : 1;
  late final AnimationController _outfit = AnimationController(
    vsync: this,
    duration: MotionTokens.transition,
    value: 1,
  );
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: MotionTokens.character,
  )..addListener(_followGaze);
  late final AnimationController _transition = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
    value: 1,
  );
  late final Listenable _frames = Listenable.merge([
    _motion,
    _transition,
    _burst,
    _outfit,
  ]);
  bool get _canAnimate =>
      !_loadFailed &&
      widget.animate &&
      !widget.reducedMotion &&
      !MediaQuery.disableAnimationsOf(context) &&
      TickerMode.valuesOf(context).enabled &&
      _foreground;
  NovaRigPose _pose() => _fromPose.lerp(
    NovaRigPose.forMood(
      _targetMood,
      _canAnimate ? _motion.value : 0,
      lookAround: _idleLoops % 4 == 3,
    ),
    _canAnimate ? _transition.value : 1,
  );
  NovaFacePose _face() => _fromFace.lerp(
    NovaFacePose.forMood(_targetMood, _targetFaceOverride),
    _canAnimate ? _transition.value : 1,
  );
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    _assets = NovaRigAssets.loaded;
    if (_assets == null) _load();
  }

  Future<void> _load() async {
    try {
      final data = await NovaRigAssets.load();
      if (mounted) {
        setState(() {
          _assets = data;
          _loadFailed = false;
        });
        _sync();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loadFailed = true);
        _sync();
      }
    }
  }

  void _followGaze() {
    if (_motion.value < _lastCycle) _idleLoops++;
    _lastCycle = _motion.value;
    _gaze = Offset.lerp(_gaze, _gazeTarget, .13)!;
  }

  Color _suit(String outfit) => switch (outfit) {
    'Aurora' => const Color(0xFF48D7E8),
    'Stardust' => const Color(0xFFF8CB79),
    _ => const Color(0xFFA78BFA),
  };
  Color get _suitColor => Color.lerp(
    _fromSuit,
    _suit(widget.outfit),
    _canAnimate ? _outfit.value : 1,
  )!;
  double get _suitTint =>
      _fromTint +
      ((widget.outfit == 'Original' ? 0.0 : 1.0) - _fromTint) *
          (_canAnimate ? _outfit.value : 1);

  void _burstOnce() {
    if (_canAnimate) {
      _burst.forward(from: 0);
    } else {
      _burst.value = 1;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
    if (!_started) {
      _started = true;
      if (widget.mood == NovaMood.happy ||
          widget.mood == NovaMood.celebrating) {
        _burstOnce();
      }
    }
  }

  @override
  void didUpdateWidget(NovaCharacter old) {
    super.didUpdateWidget(old);
    if (old.outfit != widget.outfit) {
      _fromSuit = Color.lerp(_fromSuit, _suit(old.outfit), _outfit.value)!;
      _fromTint +=
          ((old.outfit == 'Original' ? 0.0 : 1.0) - _fromTint) * _outfit.value;
      if (_canAnimate) {
        _outfit.forward(from: 0);
      } else {
        _outfit.value = 1;
      }
    }
    final expression =
        widget.expression ?? NovaFacePose.expressionForMood(widget.mood);
    if (old.mood != widget.mood || expression != _targetExpression) {
      _fromPose = _pose();
      _fromFace = _face();
      _targetMood = widget.mood;
      _targetExpression = expression;
      _targetFaceOverride = widget.expression;
      if (_canAnimate) {
        _transition.animateWith(SpringSimulation(_spring, 0, 1, 0));
      } else {
        _transition.value = 1;
      }
    }
    if ((old.mood != widget.mood || old.eventId != widget.eventId) &&
        (widget.mood == NovaMood.happy ||
            widget.mood == NovaMood.celebrating)) {
      _burstOnce();
    }
    _sync();
  }

  void _sync() {
    if (_canAnimate) {
      if (!_motion.isAnimating) {
        _motion.repeat();
      }
      if (!_transition.isAnimating && (_transition.value - 1).abs() > .002) {
        _transition.animateWith(
          SpringSimulation(_spring, _transition.value, 1, 0),
        );
      }
    } else {
      _motion.stop();
      _transition.stop();
      _burst.stop();
      _burst.value = 1;
      _outfit.stop();
      _outfit.value = 1;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _motion.dispose();
    _transition.dispose();
    _burst.dispose();
    _outfit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        'Nova companion, ${widget.mood.name}${widget.expression == null ? '' : ', ${widget.expression!.name} expression'}',
    image: true,
    button: widget.onTap != null,
    child: MouseRegion(
      cursor: widget.onTap == null
          ? MouseCursor.defer
          : SystemMouseCursors.click,
      onHover: (event) {
        final w = widget.width ?? widget.size, h = widget.height ?? widget.size;
        _gazeTarget = Offset(
          (event.localPosition.dx / w * 2 - 1).clamp(-1, 1),
          (event.localPosition.dy / h * 2 - 1).clamp(-1, 1),
        );
      },
      onExit: (_) => _gazeTarget = Offset.zero,
      child: GestureDetector(
        onTap: widget.onTap,
        child: RepaintBoundary(
          child: SizedBox(
            width: widget.width ?? widget.size,
            height: widget.height ?? widget.size,
            child: _loadFailed
                ? Center(
                    child: IconButton(
                      tooltip: 'Reload Nova',
                      onPressed: () {
                        setState(() => _loadFailed = false);
                        _load();
                      },
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                  )
                : _assets == null
                ? Center(
                    child: Semantics(
                      label: 'Loading Nova',
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        size: 24,
                      ),
                    ),
                  )
                : FittedBox(
                    fit: widget.fit,
                    child: AnimatedBuilder(
                      animation: _frames,
                      builder: (context, child) => SizedBox(
                        width: 320,
                        height: 360,
                        child: CustomPaint(
                          painter: NovaRigPainter(
                            assets: _assets!,
                            pose: _pose(),
                            face: _face(),
                            cycle: _canAnimate ? _motion.value : 0,
                            burst: _burst.value,
                            motion: _canAnimate,
                            floating: widget.floating,
                            energy: widget.energy.clamp(0, 1),
                            amplitude: widget.amplitude,
                            outfit: widget.outfit,
                            suitColor: _suitColor,
                            suitTint: _suitTint,
                            mood: _targetMood,
                            gaze: _canAnimate
                                ? _gaze +
                                      Offset(
                                        _targetMood == NovaMood.lookAround
                                            ? math.sin(
                                                _motion.value * math.pi * 2,
                                              )
                                            : _targetMood == NovaMood.idle &&
                                                  _idleLoops % 4 == 3
                                            ? NovaRigPose.idleLook(
                                                _motion.value,
                                              )
                                            : 0,
                                        0,
                                      )
                                : Offset.zero,
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    ),
  );
}
