// lib/models/class_model.dart
class SchoolClass { // Renamed to SchoolClass to avoid conflict with Dart's 'class' keyword
  final int id;
  final String name;
  final int school; // School ID
  final String? schoolName; // Denormalized for display


  SchoolClass({
    required this.id,
    required this.name,
    required this.school,
    this.schoolName,

  });

  factory SchoolClass.fromJson(Map<String, dynamic> json) {
    return SchoolClass(
      id: json['id'],
      name: json['name'],
      school: json['school'],
      schoolName: json['school_name'] as String?, // From Django serializer

    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'school': school,

    };
  }
}