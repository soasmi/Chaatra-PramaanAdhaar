import 'package:cloud_firestore/cloud_firestore.dart';

class TeacherModel {
  final String id;
  final String name;
  final String subject;
  final String campus;
  final DateTime? createdAt;

  TeacherModel({
    required this.id,
    required this.name,
    required this.subject,
    required this.campus,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'subject': subject,
      'campus': campus,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }

  factory TeacherModel.fromMap(Map<String, dynamic> map, String documentId) {
    return TeacherModel(
      id: map['id'] ?? documentId,
      name: map['name'] ?? '',
      subject: map['subject'] ?? '',
      campus: map['campus'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  TeacherModel copyWith({
    String? id,
    String? name,
    String? subject,
    String? campus,
    DateTime? createdAt,
  }) {
    return TeacherModel(
      id: id ?? this.id,
      name: name ?? this.name,
      subject: subject ?? this.subject,
      campus: campus ?? this.campus,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
