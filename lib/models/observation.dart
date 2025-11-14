class Observation {
  int? id;
  int hikeId;
  String observation;
  DateTime time;
  String? comments;

  Observation({
    this.id,
    required this.hikeId,
    required this.observation,
    required this.time,
    this.comments,
  });

  factory Observation.fromMap(Map<String, dynamic> map) {
    return Observation(
      id: map['id'],
      hikeId: map['hikeId'],
      observation: map['observation'],
      time: DateTime.parse(map['time']),
      comments: map['comments'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hikeId': hikeId,
      'observation': observation,
      'time': time.toIso8601String(),
      'comments': comments,
    };
  }
}