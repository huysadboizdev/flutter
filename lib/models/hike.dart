class Hike {
  int? id;
  String name;
  String location;
  DateTime date;
  bool parking;        // Yes/No
  double lengthKm;
  String difficulty;   // Easy/Moderate/Hard
  String? description; // optional
  String? weather;     // custom optional
  int? groupSize;      // custom optional

  Hike({
    this.id,
    required this.name,
    required this.location,
    required this.date,
    required this.parking,
    required this.lengthKm,
    required this.difficulty,
    this.description,
    this.weather,
    this.groupSize,
  });

  factory Hike.fromMap(Map<String, dynamic> m) => Hike(
    id: m['id'] as int?,
    name: m['name'],
    location: m['location'],
    date: DateTime.parse(m['date']),
    parking: (m['parking'] as int) == 1,
    lengthKm: (m['length_km'] as num).toDouble(),
    difficulty: m['difficulty'],
    description: m['description'],
    weather: m['weather'],
    groupSize: m['group_size'],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'location': location,
    'date': date.toIso8601String(),
    'parking': parking ? 1 : 0,
    'length_km': lengthKm,
    'difficulty': difficulty,
    'description': description,
    'weather': weather,
    'group_size': groupSize,
  };
}
