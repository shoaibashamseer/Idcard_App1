// lib/models/student_model.dart
class Student {
  final int id;
  final String name;
  final String? dob; // YYYY-MM-DD
  final String? gender;
  final String? bloodGroup;
  final String? address;
  final String? parentName;
  final String? parentPhone;
  final String? parentEmail;
  final String? photoUrl; // URL to the photo
  final bool isFinalSubmitted;

  // Foreign key IDs
  final int schoolId;
  final int classId;
  final int? divisionId;

  // Denormalized names for display (from Django serializer)
  final String schoolName;
  final String className;
  final String? divisionName;

  Student({
    required this.id,
    required this.name,
    this.dob,
    this.gender,
    this.bloodGroup,
    this.address,
    this.parentName,
    this.parentPhone,
    this.parentEmail,
    this.photoUrl,
    required this.isFinalSubmitted,
    required this.schoolId,
    required this.classId,
    this.divisionId,
    required this.schoolName,
    required this.className,
    this.divisionName,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'],
      name: json['name'],
      dob: json['dob'],
      gender: json['gender'],
      bloodGroup: json['blood_group'],
      address: json['address'],
      parentName: json['parent_name'],
      parentPhone: json['parent_phone'],
      parentEmail: json['parent_email'],
      photoUrl: json['photo'], // Django returns URL for ImageField
      isFinalSubmitted: json['is_final_submitted'],
      schoolId: json['school'],
      classId: json['class_obj'], // Match Django field name
      divisionId: json['division'],
      schoolName: json['school_name'],
      className: json['class_name'],
      divisionName: json['division_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'dob': dob,
      'gender': gender,
      'blood_group': bloodGroup,
      'address': address,
      'parent_name': parentName,
      'parent_phone': parentPhone,
      'parent_email': parentEmail,
      'photo': photoUrl, // When sending back, send as URL or handle as File for upload
      'is_final_submitted': isFinalSubmitted,
      'school': schoolId,
      'class_obj': classId,
      'division': divisionId,
    };
  }
}