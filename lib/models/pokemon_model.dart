class PokemonModel {
  final int number;
  final String name;
  final String imageUrl;
  final String shinyImageUrl;
  final String type;
  final String category;
  final String description;
  final double heightMeters;
  final double weightKg;
  final Map<String, int> stats;

  const PokemonModel({
    required this.number,
    required this.name,
    required this.imageUrl,
    this.shinyImageUrl = '',
    required this.type,
    required this.category,
    required this.description,
    this.heightMeters = 0.0,
    this.weightKg = 0.0,
    this.stats = const {},
  });

  PokemonModel copyWith({
    int? number,
    String? name,
    String? imageUrl,
    String? shinyImageUrl,
    String? type,
    String? category,
    String? description,
    double? heightMeters,
    double? weightKg,
    Map<String, int>? stats,
  }) {
    return PokemonModel(
      number: number ?? this.number,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      shinyImageUrl: shinyImageUrl ?? this.shinyImageUrl,
      type: type ?? this.type,
      category: category ?? this.category,
      description: description ?? this.description,
      heightMeters: heightMeters ?? this.heightMeters,
      weightKg: weightKg ?? this.weightKg,
      stats: stats ?? this.stats,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'name': name,
      'imageUrl': imageUrl,
      'shinyImageUrl': shinyImageUrl,
      'type': type,
      'category': category,
      'description': description,
      'heightMeters': heightMeters,
      'weightKg': weightKg,
      'stats': stats,
    };
  }

  factory PokemonModel.fromJson(Map<String, dynamic> json) {
    final rawStats = json['stats'] as Map<String, dynamic>?;
    final parsedStats = <String, int>{};
    if (rawStats != null) {
      rawStats.forEach((key, value) {
        if (value is num) {
          parsedStats[key] = value.toInt();
        }
      });
    }

    return PokemonModel(
      number: (json['number'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '???',
      imageUrl: json['imageUrl'] as String? ?? '',
      shinyImageUrl: json['shinyImageUrl'] as String? ?? '',
      type: json['type'] as String? ?? '',
      category: json['category'] as String? ?? '',
      description: json['description'] as String? ?? '',
      heightMeters: (json['heightMeters'] as num?)?.toDouble() ?? 0.0,
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0.0,
      stats: parsedStats,
    );
  }

  factory PokemonModel.empty() {
    return const PokemonModel(
      number: 0,
      name: '???',
      imageUrl: '',
      shinyImageUrl: '',
      type: '',
      category: '',
      description: '',
      heightMeters: 0.0,
      weightKg: 0.0,
      stats: {},
    );
  }
}
