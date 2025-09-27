class PhasePoints {
  final int id;
  final String name;
  final int totalPoints;

  PhasePoints({
    required this.id,
    required this.name,
    required this.totalPoints,
  });

  factory PhasePoints.fromJson(Map<String, dynamic> json) {
    return PhasePoints(
      id: json['id'],
      name: json['name'],
      totalPoints: json['total_points'],
    );
  }
}