class Project {
  final String name;
  final String status;
  final bool? validated;
  final int? finalMark;
  final String slug;
  final List<int> cursusIds;
  final int teamId;

  Project({
    required this.name,
    required this.status,
    this.validated,
    this.finalMark,
    required this.slug,
    required this.cursusIds,
    required this.teamId
  });

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    name: "Deprecated",
    status: "Deprecated",
    slug: "",
    cursusIds: [],
    teamId: 0,
  );
}