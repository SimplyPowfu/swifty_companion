class Campus {
  final int id;
  final String name;

  Campus({
    required this.id,
    required this.name
  });

  factory Campus.fromJson(Map<String, dynamic> json) => Campus(
    id: json['id'],
    name: json['name']
  );
}