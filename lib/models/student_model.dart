import 'package:cloud_firestore/cloud_firestore.dart';

class StudentModel {
  final String id; // Represents the user document ID / Auth UID if they were signed up, or just a random doc ID if uploaded.
  final String email; // Optional now that students don't log in
  final String admissionId;
  final String? photoUrl;
  final String? qrUrl;
  final DateTime? createdAt;
  final bool isAlumni;

  // English Fields
  final String? nameEn;
  final String? dobEn;
  final String? cityEn;
  final String? fatherNameEn;
  final String? motherNameEn;
  final String? classEn;
  final String? branchEn; // Branch
  final String? yearSemEn; // Year/Sem
  final String? campusNameEn;

  // Hindi Fields
  final String? nameHi;
  final String? dobHi;
  final String? cityHi;
  final String? fatherNameHi;
  final String? motherNameHi;
  final String? classHi;
  final String? branchHi;
  final String? yearSemHi;
  final String? campusNameHi;

  // Common Contact Fields
  final String? primaryContactNumber;
  final String? secondaryContactNumber;
  final String? bloodGroup;

  StudentModel({
    required this.id,
    this.email = '',
    this.admissionId = '',
    this.photoUrl,
    this.qrUrl,
    this.createdAt,
    this.isAlumni = false,
    
    this.nameEn,
    this.dobEn,
    this.cityEn,
    this.fatherNameEn,
    this.motherNameEn,
    this.classEn,
    this.branchEn,
    this.yearSemEn,
    this.campusNameEn,

    this.primaryContactNumber,
    this.secondaryContactNumber,
    this.bloodGroup,

    this.nameHi,
    this.dobHi,
    this.cityHi,
    this.fatherNameHi,
    this.motherNameHi,
    this.classHi,
    this.branchHi,
    this.yearSemHi,
    this.campusNameHi,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'admissionId': admissionId,
      'photoUrl': photoUrl,
      'qrUrl': qrUrl,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'isAlumni': isAlumni,
      
      'name_en': nameEn,
      'dob_en': dobEn,
      'city_en': cityEn,
      'father_name_en': fatherNameEn,
      'mother_name_en': motherNameEn,
      'class_en': classEn,
      'branch_en': branchEn,
      'yearSem_en': yearSemEn,
      'campusName_en': campusNameEn,
      
      'primary_contact': primaryContactNumber,
      'secondary_contact': secondaryContactNumber,
      'blood_group': bloodGroup,

      'name_hi': nameHi,
      'dob_hi': dobHi,
      'city_hi': cityHi,
      'father_name_hi': fatherNameHi,
      'mother_name_hi': motherNameHi,
      'class_hi': classHi,
      'branch_hi': branchHi,
      'yearSem_hi': yearSemHi,
      'campusName_hi': campusNameHi,
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map, String documentId) {
    return StudentModel(
      id: map['id'] ?? documentId,
      email: map['email'] ?? '',
      admissionId: map['admissionId'] ?? '',
      photoUrl: map['photoUrl'],
      qrUrl: map['qrUrl'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      isAlumni: map['isAlumni'] ?? false,
      
      nameEn: map['name_en'],
      dobEn: map['dob_en'],
      cityEn: map['city_en'],
      fatherNameEn: map['father_name_en'],
      motherNameEn: map['mother_name_en'],
      classEn: map['class_en'],
      branchEn: map['branch_en'],
      yearSemEn: map['yearSem_en'],
      campusNameEn: map['campusName_en'],
      
      primaryContactNumber: map['primary_contact'],
      secondaryContactNumber: map['secondary_contact'],
      bloodGroup: map['blood_group'],

      nameHi: map['name_hi'],
      dobHi: map['dob_hi'],
      cityHi: map['city_hi'],
      fatherNameHi: map['father_name_hi'],
      motherNameHi: map['mother_name_hi'],
      classHi: map['class_hi'],
      branchHi: map['branch_hi'],
      yearSemHi: map['yearSem_hi'],
      campusNameHi: map['campusName_hi'],
    );
  }

  StudentModel copyWith({
    String? id,
    String? email,
    String? admissionId,
    String? photoUrl,
    String? qrUrl,
    DateTime? createdAt,
    bool? isAlumni,
    String? nameEn,
    String? dobEn,
    String? cityEn,
    String? fatherNameEn,
    String? motherNameEn,
    String? classEn,
    String? branchEn,
    String? yearSemEn,
    String? campusNameEn,
    String? primaryContactNumber,
    String? secondaryContactNumber,
    String? bloodGroup,
    String? nameHi,
    String? dobHi,
    String? cityHi,
    String? fatherNameHi,
    String? motherNameHi,
    String? classHi,
    String? branchHi,
    String? yearSemHi,
    String? campusNameHi,
  }) {
    return StudentModel(
      id: id ?? this.id,
      email: email ?? this.email,
      admissionId: admissionId ?? this.admissionId,
      photoUrl: photoUrl ?? this.photoUrl,
      qrUrl: qrUrl ?? this.qrUrl,
      createdAt: createdAt ?? this.createdAt,
      isAlumni: isAlumni ?? this.isAlumni,
      nameEn: nameEn ?? this.nameEn,
      dobEn: dobEn ?? this.dobEn,
      cityEn: cityEn ?? this.cityEn,
      fatherNameEn: fatherNameEn ?? this.fatherNameEn,
      motherNameEn: motherNameEn ?? this.motherNameEn,
      classEn: classEn ?? this.classEn,
      branchEn: branchEn ?? this.branchEn,
      yearSemEn: yearSemEn ?? this.yearSemEn,
      campusNameEn: campusNameEn ?? this.campusNameEn,
      primaryContactNumber: primaryContactNumber ?? this.primaryContactNumber,
      secondaryContactNumber: secondaryContactNumber ?? this.secondaryContactNumber,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      nameHi: nameHi ?? this.nameHi,
      dobHi: dobHi ?? this.dobHi,
      cityHi: cityHi ?? this.cityHi,
      fatherNameHi: fatherNameHi ?? this.fatherNameHi,
      motherNameHi: motherNameHi ?? this.motherNameHi,
      classHi: classHi ?? this.classHi,
      branchHi: branchHi ?? this.branchHi,
      yearSemHi: yearSemHi ?? this.yearSemHi,
      campusNameHi: campusNameHi ?? this.campusNameHi,
    );
  }
}
