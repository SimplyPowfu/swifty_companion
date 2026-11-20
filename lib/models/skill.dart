class Skill {
  final int id;
  final String name;
  final double level;

  Skill({
    required this.id,
    required this.name,
    required this.level
  });

  factory Skill.fromJson(Map<String, dynamic> json) => Skill(
    id: json['id'],
    name: json['name'],
    level: (json['level'] as num).toDouble(),
  );
}