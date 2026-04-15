import 'package:cloud_firestore/cloud_firestore.dart';

class AdminModel {
  final String uid;
  final String email;
  final DateTime? createdAt;

  AdminModel({
    required this.uid,
    required this.email,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'role': 'admin', // For backwards compatibility if queried together
    };
  }

  factory AdminModel.fromMap(Map<String, dynamic> map, String documentId) {
    return AdminModel(
      uid: map['uid'] ?? documentId,
      email: map['email'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
