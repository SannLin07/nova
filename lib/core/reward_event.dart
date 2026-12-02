enum NovaAchievement {
  firstSteps('First steps'),
  inTheFlow('In the flow'),
  onARoll('On a roll'),
  spaceAdventurer('Space adventurer');

  const NovaAchievement(this.label);
  final String label;
}

/// Ephemeral presentation evidence of a completed business transaction.
/// It is never persisted or consumed to award XP.
final class NovaRewardEvent {
  NovaRewardEvent({
    required this.sequence,
    required this.xp,
    required this.level,
    required this.leveledUp,
    required Iterable<NovaAchievement> achievements,
  }) : achievements = List.unmodifiable(achievements);
  final int sequence, xp, level;
  final bool leveledUp;
  final List<NovaAchievement> achievements;
}
