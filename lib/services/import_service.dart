import 'package:csv/csv.dart';
import '../models/student_model.dart';
import 'student_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Result object returned from [ImportService.importFromCsv].
class ImportResult {
  final int successCount;
  final int failureCount;
  final List<String> errors;

  const ImportResult({
    required this.successCount,
    required this.failureCount,
    required this.errors,
  });

  bool get hasErrors => errors.isNotEmpty;
}

class ImportService {
  final StudentService _studentService;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  ImportService(this._studentService);

  // ---------------------------------------------------------------------------
  // CSV column → StudentModel field name mapping (English + Hindi headers)
  // ---------------------------------------------------------------------------
  static const Map<String, String> _headerMapping = {
    // English headers
    'name': 'nameEn',
    'name (english)': 'nameEn',
    'id': 'admissionId',
    'admission id': 'admissionId',
    'dob': 'dobEn',
    'date of birth': 'dobEn',
    'class': 'classEn',
    'year/sem': 'yearSemEn',
    'year / sem': 'yearSemEn',
    "father's name": 'fatherNameEn',
    'father name': 'fatherNameEn',
    "mother's name": 'motherNameEn',
    'mother name': 'motherNameEn',
    'city': 'cityEn',
    'branch': 'branchEn',
    'campus': 'campusNameEn',
    'campus name': 'campusNameEn',
    'primary contact': 'primaryContactNumber',
    'primary contact number': 'primaryContactNumber',
    'secondary contact': 'secondaryContactNumber',
    'secondary contact number': 'secondaryContactNumber',
    'blood group': 'bloodGroup',
    'email': 'email',

    // Hindi headers (Unicode — no case folding needed)
    'नाम': 'nameHi',
    'पहचान संख्या': 'admissionId',
    'जन्म तिथि': 'dobHi',
    'कक्षा': 'classHi',
    'वर्ष / सेमेस्टर': 'yearSemHi',
    'वर्ष/सेमेस्टर': 'yearSemHi',
    'पिता का नाम': 'fatherNameHi',
    'माता का नाम': 'motherNameHi',
    'शहर': 'cityHi',
    'परिसर': 'branchHi',
    'परिसर (branch)': 'branchHi',
    'प्राथमिक संपर्क नंबर': 'primaryContactNumber',
    'द्वितीयक संपर्क नंबर': 'secondaryContactNumber',
  };

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Parses [csvString] (UTF-8 or Latin-1, with or without BOM) and inserts
  /// each valid row as a student document in Firestore.
  ///
  /// Returns an [ImportResult] with success/failure counts and per-row error
  /// messages so the caller can display a detailed summary to the user.
  Future<ImportResult> importFromCsv(String csvString) async {
    // 1. Strip UTF-8 BOM if present
    final cleaned = csvString.startsWith('\uFEFF')
        ? csvString.substring(1)
        : csvString;

    // 2. Normalise line endings (Windows \r\n → \n)
    final normalised = cleaned.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

    // 3. Parse CSV
    List<List<dynamic>> rows;
    try {
      rows = const CsvToListConverter(eol: '\n').convert(normalised);
    } catch (e) {
      return ImportResult(
        successCount: 0,
        failureCount: 0,
        errors: ['Failed to parse CSV file: $e'],
      );
    }

    if (rows.length < 2) {
      return ImportResult(
        successCount: 0,
        failureCount: 0,
        errors: ['CSV file is empty or contains only a header row.'],
      );
    }

    // 4. Map header row
    final rawHeaders = rows.first;
    final headers = rawHeaders.map((h) {
      final s = h.toString().trim();
      // Fold ASCII to lowercase for English headers; keep Unicode as-is
      return s.codeUnits.every((c) => c < 128) ? s.toLowerCase() : s;
    }).toList();

    int successCount = 0;
    int failureCount = 0;
    final List<String> errors = [];

    // 5. Process data rows
    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];
      // Skip blank rows
      if (row.isEmpty || row.every((cell) => cell.toString().trim().isEmpty)) {
        continue;
      }

      try {
        final Map<String, dynamic> rowData = {};

        for (int j = 0; j < headers.length && j < row.length; j++) {
          final header = headers[j];
          final mappedField = _headerMapping[header];
          if (mappedField != null) {
            final val = row[j].toString().trim();
            if (val.isNotEmpty) rowData[mappedField] = val;
          }
        }

        if (rowData.isEmpty) {
          failureCount++;
          errors.add('Row ${i + 1}: No recognised columns — row skipped.');
          continue;
        }

        // Auto-generate admission ID if absent
        String admissionId = rowData['admissionId'] as String? ?? '';
        if (admissionId.isEmpty) {
          admissionId = await _studentService.generateNewAdmissionId();
        }

        final student = StudentModel(
          id: _db.collection('students').doc().id,
          admissionId: admissionId,
          email: rowData['email'] as String? ?? '',
          nameEn: rowData['nameEn'] as String?,
          nameHi: rowData['nameHi'] as String?,
          dobEn: rowData['dobEn'] as String?,
          dobHi: rowData['dobHi'] as String?,
          classEn: rowData['classEn'] as String?,
          classHi: rowData['classHi'] as String?,
          yearSemEn: rowData['yearSemEn'] as String?,
          yearSemHi: rowData['yearSemHi'] as String?,
          fatherNameEn: rowData['fatherNameEn'] as String?,
          fatherNameHi: rowData['fatherNameHi'] as String?,
          motherNameEn: rowData['motherNameEn'] as String?,
          motherNameHi: rowData['motherNameHi'] as String?,
          cityEn: rowData['cityEn'] as String?,
          cityHi: rowData['cityHi'] as String?,
          branchEn: rowData['branchEn'] as String?,
          branchHi: rowData['branchHi'] as String?,
          campusNameEn: rowData['campusNameEn'] as String?,
          primaryContactNumber: rowData['primaryContactNumber'] as String?,
          secondaryContactNumber: rowData['secondaryContactNumber'] as String?,
          bloodGroup: rowData['bloodGroup'] as String?,
          createdAt: DateTime.now(),
        );

        await _studentService.saveStudent(student);
        successCount++;
      } catch (e) {
        failureCount++;
        errors.add('Row ${i + 1}: $e');
      }
    }

    return ImportResult(
      successCount: successCount,
      failureCount: failureCount,
      errors: errors,
    );
  }
}
