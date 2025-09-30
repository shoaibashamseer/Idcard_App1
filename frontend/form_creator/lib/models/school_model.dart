// lib/models/school_model.dart
class School {
  final int id;
  final String name;
  final String? address;
  final String? contactPerson;
  final String? phoneNumber;
  final String? email;

  School({
    required this.id,
    required this.name,
    this.address,
    this.contactPerson,
    this.phoneNumber,
    this.email,
  });

  factory School.fromJson(Map<String, dynamic> json) {
    return School(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      contactPerson: json['contact_person'],
      phoneNumber: json['phone_number'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'contact_person': contactPerson,
      'phone_number': phoneNumber,
      'email': email,
    };
  }
}