import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/teacher_model.dart';

class TeacherService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> saveTeacher(TeacherModel teacher) async {
    await _db.collection('teachers').doc(teacher.id).set(teacher.toMap(), SetOptions(merge: true));
  }

  Future<TeacherModel?> getTeacher(String id) async {
    final doc = await _db.collection('teachers').doc(id).get();
    if (doc.exists) {
      return TeacherModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  Future<void> deleteTeacher(String id) async {
    await _db.collection('teachers').doc(id).delete();
  }

  Stream<List<TeacherModel>> getTeachersStream() {
    return _db.collection('teachers').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => TeacherModel.fromMap(doc.data(), doc.id)).toList();
    });
  }
}
