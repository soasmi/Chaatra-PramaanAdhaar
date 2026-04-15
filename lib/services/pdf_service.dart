import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:http/http.dart' as http;
import '../models/student_model.dart';
import '../utils/app_constants.dart';

class PdfService {
  // ─── Colors ────────────────────────────────────────────────────────────────
  static final _headerBg = PdfColor.fromHex('#5C3D2E');   // deep terracotta
  static final _accentBg = PdfColor.fromHex('#E8D5B7');   // warm beige
  static final _divider = PdfColor.fromHex('#C49A6C');     // gold divider
  static const _white = PdfColors.white;

  // ─── Public API ────────────────────────────────────────────────────────────

  Future<void> generateIdCard(StudentModel student) async {
    final pdf = pw.Document();

    // Load student photo (nullable)
    pw.ImageProvider? photoImage;
    if (student.photoUrl != null && student.photoUrl!.isNotEmpty) {
      try {
        final resp = await http.get(Uri.parse(student.photoUrl!));
        if (resp.statusCode == 200) {
          photoImage = pw.MemoryImage(resp.bodyBytes);
        }
      } catch (_) {
        // Photo unavailable — render placeholder
      }
    }

    // A6 Landscape: 148 mm × 105 mm  → perfect ID card size
    const pageFormat = PdfPageFormat(
      148 * PdfPageFormat.mm,
      105 * PdfPageFormat.mm,
      marginAll: 0,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: pageFormat,
        build: (pw.Context ctx) => _buildCard(student, photoImage),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // ─── Card Layout ───────────────────────────────────────────────────────────

  pw.Widget _buildCard(StudentModel student, pw.ImageProvider? photo) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        _buildHeader(student),
        pw.Expanded(
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              _buildPhotoColumn(photo),
              _buildInfoColumn(student),
              _buildQrColumn(student),
            ],
          ),
        ),
        _buildFooter(student),
      ],
    );
  }

  // ─── Header Band ───────────────────────────────────────────────────────────

  pw.Widget _buildHeader(StudentModel student) {
    return pw.Container(
      color: _headerBg,
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                AppConstants.institutionName.toUpperCase(),
                style: pw.TextStyle(
                  color: _white,
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                student.campusNameEn ?? AppConstants.defaultCampusName,
                style: const pw.TextStyle(color: PdfColors.amber, fontSize: 7),
              ),
            ],
          ),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: pw.BoxDecoration(
              color: _white,
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
            ),
            child: pw.Text(
              'STUDENT ID CARD',
              style: pw.TextStyle(
                color: _headerBg,
                fontWeight: pw.FontWeight.bold,
                fontSize: 7,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Left Column: Photo ─────────────────────────────────────────────────────

  pw.Widget _buildPhotoColumn(pw.ImageProvider? photo) {
    return pw.Container(
      width: 80,
      color: _accentBg,
      padding: const pw.EdgeInsets.all(8),
      child: pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.Container(
            width: 64,
            height: 72,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: _divider, width: 1.5),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
              color: PdfColors.grey200,
            ),
            child: photo != null
                ? pw.ClipRRect(
                    horizontalRadius: 4,
                    verticalRadius: 4,
                    child: pw.Image(photo, fit: pw.BoxFit.cover),
                  )
                : pw.Center(
                    child: pw.Text(
                      'PHOTO',
                      style: pw.TextStyle(
                        color: PdfColors.grey500,
                        fontSize: 8,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ─── Centre Column: Student Info ────────────────────────────────────────────

  pw.Widget _buildInfoColumn(StudentModel student) {
    return pw.Expanded(
      child: pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            // Name
            pw.Text(
              (student.nameEn ?? 'Name Not Available').toUpperCase(),
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 11,
                color: _headerBg,
              ),
            ),
            if (student.nameHi != null && student.nameHi!.isNotEmpty) ...[
              pw.SizedBox(height: 2),
              pw.Text(student.nameHi!, style: const pw.TextStyle(fontSize: 9)),
            ],
            pw.SizedBox(height: 6),
            pw.Container(height: 0.5, color: _divider),
            pw.SizedBox(height: 6),

            _infoRow('ID', student.admissionId),
            _infoRow('Class', _joinNonEmpty([student.classEn, student.yearSemEn])),
            _infoRow('DOB', student.dobEn),
            _infoRow('Blood', student.bloodGroup),
            _infoRow('Campus', student.campusNameEn ?? student.campusNameHi),
            _infoRow('Contact', student.primaryContactNumber),
          ],
        ),
      ),
    );
  }

  pw.Widget _infoRow(String label, String? value) {
    if (value == null || value.isEmpty) return pw.SizedBox();
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 3),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 42,
            child: pw.Text(
              '$label:',
              style: pw.TextStyle(
                fontSize: 7,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey700,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(value, style: const pw.TextStyle(fontSize: 7.5)),
          ),
        ],
      ),
    );
  }

  // ─── Right Column: QR Code ──────────────────────────────────────────────────

  pw.Widget _buildQrColumn(StudentModel student) {
    final qrData = AppConstants.studentProfileUrl(student.id);
    return pw.Container(
      width: 80,
      color: _accentBg,
      padding: const pw.EdgeInsets.all(8),
      child: pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.BarcodeWidget(
            data: qrData,
            barcode: pw.Barcode.qrCode(),
            width: 64,
            height: 64,
            backgroundColor: _white,
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Scan to Verify',
            style: const pw.TextStyle(fontSize: 6, color: PdfColors.grey600),
          ),
        ],
      ),
    );
  }

  // ─── Footer Strip ───────────────────────────────────────────────────────────

  pw.Widget _buildFooter(StudentModel student) {
    return pw.Container(
      color: _headerBg,
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Father: ${student.fatherNameEn ?? student.fatherNameHi ?? '—'}',
            style: const pw.TextStyle(color: _white, fontSize: 7),
          ),
          pw.Text(
            'Mother: ${student.motherNameEn ?? student.motherNameHi ?? '—'}',
            style: const pw.TextStyle(color: _white, fontSize: 7),
          ),
          pw.Text(
            'City: ${student.cityEn ?? student.cityHi ?? '—'}',
            style: const pw.TextStyle(color: _white, fontSize: 7),
          ),
          if (student.isAlumni)
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: pw.BoxDecoration(
                color: PdfColors.amber,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3)),
              ),
              child: pw.Text(
                'ALUMNI',
                style: pw.TextStyle(
                  fontSize: 6,
                  fontWeight: pw.FontWeight.bold,
                  color: _headerBg,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  String? _joinNonEmpty(List<String?> parts) {
    final joined = parts.where((p) => p != null && p.isNotEmpty).join(' | ');
    return joined.isEmpty ? null : joined;
  }
}
