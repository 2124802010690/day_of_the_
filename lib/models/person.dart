class Person {
  final String personId;
  final String fullName;
  final String? birthDate;
  final String? deathDate;
  final String? birthPlace;
  final String? deathPlace;
  final String? nationality;
  final String? biography;
  final String? notableWorks; // CSV hoặc JSON
  final String? imageUrl;
  final String? role;
  Person({
    required this.personId,
    required this.fullName,
    this.birthDate,
    this.deathDate,
    this.birthPlace,
    this.deathPlace,
    this.nationality,
    this.biography,
    this.notableWorks,
    this.imageUrl,
    this.role,
  });

  factory Person.fromMap(Map<String, dynamic> map) {
    return Person(
      personId: map['person_id'],
      fullName: map['full_name'],
      birthDate: map['birth_date'],
      deathDate: map['death_date'],
      birthPlace: map['birth_place'],
      deathPlace: map['death_place'],
      nationality: map['nationality'],
      biography: map['biography'],
      notableWorks: map['notable_works'],
      imageUrl: map['image_url'],
      role: map['role'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'person_id': personId,
      'full_name': fullName,
      'birth_date': birthDate,
      'death_date': deathDate,
      'birth_place': birthPlace,
      'death_place': deathPlace,
      'nationality': nationality,
      'biography': biography,
      'notable_works': notableWorks,
      'image_url': imageUrl,
    };
  }
}
