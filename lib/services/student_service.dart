import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';

class StudentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> saveStudent(StudentModel student) async {
    await _db.collection('students').doc(student.id).set(student.toMap(), SetOptions(merge: true));
  }

  Future<StudentModel?> getStudent(String id) async {
    final doc = await _db.collection('students').doc(id).get();
    if (doc.exists) {
      return StudentModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  Stream<StudentModel?> studentStream(String id) {
    return _db.collection('students').doc(id).snapshots().map((doc) {
      if (doc.exists) return StudentModel.fromMap(doc.data()!, doc.id);
      return null;
    });
  }

  Future<void> deleteStudent(String id) async {
    await _db.collection('students').doc(id).delete();
  }

  Future<String> generateNewAdmissionId() async {
    // Note: This matches "VSA" prefix specifically as requested.
    // It finds the highest existing ID and increments it.
    try {
      final snapshot = await _db
          .collection('students')
          .orderBy('admissionId', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        return 'VSA001';
      }

      final lastId = snapshot.docs.first.data()['admissionId'] as String? ?? 'VSA000';
      // Extract number from end of string
      final match = RegExp(r'\d+$').firstMatch(lastId);
      if (match != null) {
        final numericPart = int.parse(match.group(0)!);
        final nextNumber = numericPart + 1;
        final prefix = lastId.substring(0, match.start);
        return '$prefix${nextNumber.toString().padLeft(3, '0')}';
      }
      return 'VSA001';
    } catch (e) {
      return 'VSA001';
    }
  }

  Stream<List<StudentModel>> getStudentsStream({bool? isAlumni}) {
    Query query = _db.collection('students');
    
    if (isAlumni != null) {
      query = query.where('isAlumni', isEqualTo: isAlumni);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => StudentModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();
    });
  }
}
