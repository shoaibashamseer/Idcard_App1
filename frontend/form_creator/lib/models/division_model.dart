// lib/models/division_model.dart
class Division {
  final int id;
  final String name;
  final int school; // School ID
  final int classObj; // Class ID (Django's class_obj)
  final String schoolName; // Denormalized for display
  final String className; // Denormalized for display

  Division({
    required this.id,
    required this.name,
    required this.school,
    required this.classObj,
    required this.schoolName,
    required this.className,
  });

  factory Division.fromJson(Map<String, dynamic> json) {
    return Division(
      id: json['id'],
      name: json['name'],
      school: json['school'],
      classObj: json['class_obj'], // Match Django field name
      schoolName: json['school_name'],
      className: json['class_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'school': school,
      'class_obj': classObj, // Match Django field name
    };
  }
}