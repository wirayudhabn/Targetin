/// Model data untuk satu mata kuliah dalam sebuah semester.
class Course {
  final int? id;
  final int semesterId;
  final String name;
  final int credits;
  final String grade;

  const Course({
    this.id,
    required this.semesterId,
    required this.name,
    required this.credits,
    required this.grade,
  });

  /// Mengubah objek Course menjadi Map untuk disimpan ke SQLite.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'semester_id': semesterId,
      'name': name,
      'credits': credits,
      'grade': grade,
    };
  }

  /// Membuat objek Course dari Map hasil query SQLite.
  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'] as int?,
      semesterId: map['semester_id'] as int,
      name: map['name'] as String,
      credits: map['credits'] as int,
      grade: map['grade'] as String,
    );
  }

  /// Membuat salinan Course dengan perubahan field tertentu.
  Course copyWith({
    int? id,
    int? semesterId,
    String? name,
    int? credits,
    String? grade,
  }) {
    return Course(
      id: id ?? this.id,
      semesterId: semesterId ?? this.semesterId,
      name: name ?? this.name,
      credits: credits ?? this.credits,
      grade: grade ?? this.grade,
    );
  }
}
