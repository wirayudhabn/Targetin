import 'course.dart';

/// Model data untuk satu semester beserta daftar mata kuliahnya.
class Semester {
  final int? id;
  final String name;
  final int orderIndex;
  final List<Course> courses;

  const Semester({
    this.id,
    required this.name,
    required this.orderIndex,
    this.courses = const [],
  });

  /// Mengubah objek Semester menjadi Map untuk disimpan ke SQLite.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'order_index': orderIndex,
    };
  }

  /// Membuat objek Semester dari Map hasil query SQLite.
  factory Semester.fromMap(
    Map<String, dynamic> map, {
    List<Course> courses = const [],
  }) {
    return Semester(
      id: map['id'] as int?,
      name: map['name'] as String,
      orderIndex: map['order_index'] as int,
      courses: courses,
    );
  }

  /// Membuat salinan Semester dengan perubahan field tertentu.
  Semester copyWith({
    int? id,
    String? name,
    int? orderIndex,
    List<Course>? courses,
  }) {
    return Semester(
      id: id ?? this.id,
      name: name ?? this.name,
      orderIndex: orderIndex ?? this.orderIndex,
      courses: courses ?? this.courses,
    );
  }
}
