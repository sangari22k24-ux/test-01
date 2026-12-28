class SleepSound {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String assetPath; // Relative to assets/, used by AssetSource
  final String iconKey;
  final int primaryColorHex;
  final int secondaryColorHex;

  const SleepSound({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.assetPath,
    required this.iconKey,
    required this.primaryColorHex,
    required this.secondaryColorHex,
  });

  static const List<SleepSound> catalog = [
    SleepSound(
      id: 'rain',
      title: 'Gentle Rain',
      subtitle: 'Soft rainfall patter with distant warm thunder.',
      category: 'Nature',
      assetPath: 'audio/rain.wav',
      iconKey: 'rain',
      primaryColorHex: 0xFF3E5C9A,
      secondaryColorHex: 0xFF23335E,
    ),
    SleepSound(
      id: 'ocean',
      title: 'Ocean Waves',
      subtitle: 'Slow rolling surf washing softly across the shore.',
      category: 'Nature',
      assetPath: 'audio/ocean_waves.wav',
      iconKey: 'ocean',
      primaryColorHex: 0xFF2C6B85,
      secondaryColorHex: 0xFF1A3A54,
    ),
    SleepSound(
      id: 'forest',
      title: 'Forest Ambience',
      subtitle: 'Evening pine breeze with gentle night crickets.',
      category: 'Nature',
      assetPath: 'audio/forest_ambience.wav',
      iconKey: 'forest',
      primaryColorHex: 0xFF3B666B,
      secondaryColorHex: 0xFF1D3A42,
    ),
    SleepSound(
      id: 'white_noise',
      title: 'Warm White Noise',
      subtitle: 'Smooth softened static to mask distracting sounds.',
      category: 'Focus',
      assetPath: 'audio/white_noise.wav',
      iconKey: 'noise',
      primaryColorHex: 0xFF5F518F,
      secondaryColorHex: 0xFF312A54,
    ),
    SleepSound(
      id: 'instrumental',
      title: 'Soft Instrumental',
      subtitle: 'Dreamy ambient pads and delicate lullaby notes.',
      category: 'Melody',
      assetPath: 'audio/soft_instrumental.wav',
      iconKey: 'music',
      primaryColorHex: 0xFF7150A8,
      secondaryColorHex: 0xFF3A2761,
    ),
  ];
}
