
class Hike {
  int? id;
  String name;
  String location;
  String date;
  int parking;
  double lengthKm;
  String difficulty;


  String? description;


  String? notes;
  String? terrain;


  String? weather;
  int? groupSize;

  Hike({
    this.id,
    required this.name,
    required this.location,
    required this.date,
    required this.parking,
    required this.lengthKm,
    required this.difficulty,
    this.description,
    this.notes,
    this.terrain,
    this.weather,
    this.groupSize,
  });

  factory Hike.fromMap(Map<String, dynamic> map) {
    return Hike(
      id: map['id'],
      name: map['name'],
      location: map['location'],
      date: map['date'],
      parking: map['parking'],
      lengthKm: map['length_km'] is int ? (map['length_km'] as int).toDouble() : map['length_km'],
      difficulty: map['difficulty'],
      description: map['description'],
      notes: map['notes'],
      terrain: map['terrain'],
      weather: map['weather'],
      groupSize: map['group_size'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'date': date,
      'parking': parking,
      'length_km': lengthKm,
      'difficulty': difficulty,
      'description': description,
      'notes': notes,
      'terrain': terrain,
      'weather': weather,
      'group_size': groupSize,
    };
  }
}