enum PlanetSurface { ringed, cratered, ocean, volcanic, ice, banded }

enum PlanetMotion {
  orbit(24),
  libration(32),
  tide(26),
  flare(18),
  aurora(36),
  sway(28),
  frost(22),
  storm(34);

  const PlanetMotion(this.seconds);
  final int seconds;
  Duration get period => Duration(seconds: seconds);
}

final class CosmicWorld {
  const CosmicWorld(
    this.name,
    this.level,
    this.color,
    this.sky,
    this.surface,
    this.description, {
    this.motion = PlanetMotion.orbit,
  });
  final String name, description;
  final int level, color, sky;
  final PlanetSurface surface;
  final PlanetMotion motion;

  static const all = [
    CosmicWorld(
      'Nebula',
      1,
      0xFFA78BFA,
      0xFF211A3B,
      PlanetSurface.ringed,
      'Your first home among violet clouds and quiet stars.',
    ),
    CosmicWorld(
      'Moonlight',
      1,
      0xFFC6D3EB,
      0xFF17243B,
      PlanetSurface.cratered,
      'A silver moon for calm beginnings and clear intentions.',
      motion: PlanetMotion.libration,
    ),
    CosmicWorld(
      'Ocean',
      1,
      0xFF45BFE8,
      0xFF102F43,
      PlanetSurface.ocean,
      'Blue seas and little islands of possibility.',
      motion: PlanetMotion.tide,
    ),
    CosmicWorld(
      'Ember',
      2,
      0xFFEF956F,
      0xFF362022,
      PlanetSurface.volcanic,
      'A warm, glowing world for the spark that keeps you going.',
      motion: PlanetMotion.flare,
    ),
    CosmicWorld(
      'Aurora',
      3,
      0xFF48D7E8,
      0xFF123138,
      PlanetSurface.ice,
      'Cool light drifting over a peaceful, luminous horizon.',
      motion: PlanetMotion.aurora,
    ),
    CosmicWorld(
      'Rose',
      4,
      0xFFECA3CE,
      0xFF35213B,
      PlanetSurface.ringed,
      'Soft rose rings, bright dreams and room to grow.',
      motion: PlanetMotion.sway,
    ),
    CosmicWorld(
      'Glacier',
      5,
      0xFF9EDFE8,
      0xFF192D43,
      PlanetSurface.ice,
      'A crystal-blue retreat shaped by patient progress.',
      motion: PlanetMotion.frost,
    ),
    CosmicWorld(
      'Golden hour',
      10,
      0xFFF8CB79,
      0xFF382618,
      PlanetSurface.banded,
      'A golden giant to celebrate the journey you have made.',
      motion: PlanetMotion.storm,
    ),
  ];
  static CosmicWorld? named(String? name) {
    for (final world in all) {
      if (world.name == name) return world;
    }
    return null;
  }
}
