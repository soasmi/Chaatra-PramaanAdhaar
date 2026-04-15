import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/student_service.dart';
import '../services/teacher_service.dart';
import '../services/pdf_service.dart';
import '../services/import_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final studentServiceProvider = Provider<StudentService>((ref) => StudentService());
final teacherServiceProvider = Provider<TeacherService>((ref) => TeacherService());
final pdfServiceProvider = Provider<PdfService>((ref) => PdfService());
final importServiceProvider = Provider<ImportService>((ref) => ImportService(ref.read(studentServiceProvider)));

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// Since admins are logging in, we can provide the current admin email if needed.
final adminUserProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});
