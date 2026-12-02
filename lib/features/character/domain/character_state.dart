/// Semantic poses independent of the canvas or future Rive renderer.
enum NovaMood {
  idle,
  happy,
  thinking,
  working,
  celebrating,
  tired,
  encouraging,
  walking,
  lookAround,
  paused,
  sleeping,
}

enum NovaExpression { happy, thinking, sleepy, surprised, excited, focused }

final class CharacterConfiguration {
  const CharacterConfiguration({
    this.mood = NovaMood.idle,
    this.energy = 1,
    this.floating = true,
    this.reducedMotion = false,
    this.eventId,
    this.expression,
  });
  final NovaMood mood;
  final double energy;
  final bool floating;
  final bool reducedMotion;
  final String? eventId;
  final NovaExpression? expression;
  CharacterConfiguration copyWith({
    NovaMood? mood,
    double? energy,
    bool? floating,
    bool? reducedMotion,
    String? eventId,
    NovaExpression? expression,
    bool clearExpression = false,
  }) => CharacterConfiguration(
    mood: mood ?? this.mood,
    energy: energy ?? this.energy,
    floating: floating ?? this.floating,
    reducedMotion: reducedMotion ?? this.reducedMotion,
    eventId: eventId ?? this.eventId,
    expression: clearExpression ? null : expression ?? this.expression,
  );
}
